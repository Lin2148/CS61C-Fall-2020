#include "matrix.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>

// Include SSE intrinsics
#if defined(_MSC_VER)
#include <intrin.h>
#elif defined(__GNUC__) && (defined(__x86_64__) || defined(__i386__))
#include <immintrin.h>
#include <x86intrin.h>
#endif

/* Below are some intel intrinsics that might be useful
 * void _mm256_storeu_pd (double * mem_addr, __m256d a)
 * __m256d _mm256_set1_pd (double a)
 * __m256d _mm256_set_pd (double e3, double e2, double e1, double e0)
 * __m256d _mm256_loadu_pd (double const * mem_addr)
 * __m256d _mm256_add_pd (__m256d a, __m256d b)
 * __m256d _mm256_sub_pd (__m256d a, __m256d b)
 * __m256d _mm256_fmadd_pd (__m256d a, __m256d b, __m256d c)
 * __m256d _mm256_mul_pd (__m256d a, __m256d b)
 * __m256d _mm256_cmp_pd (__m256d a, __m256d b, const int imm8)
 * __m256d _mm256_and_pd (__m256d a, __m256d b)
 * __m256d _mm256_max_pd (__m256d a, __m256d b)
*/

/*
 * Generates a random double between `low` and `high`.
 */
double rand_double(double low, double high) {
    double range = (high - low);
    double div = RAND_MAX / range;
    return low + (rand() / div);
}

/*
 * Generates a random matrix with `seed`.
 */
void rand_matrix(matrix *result, unsigned int seed, double low, double high) {
    srand(seed);
    for (int i = 0; i < result->rows; i++) {
        for (int j = 0; j < result->cols; j++) {
            set(result, i, j, rand_double(low, high));
        }
    }
}

/*
 * Allocate space for a matrix struct pointed to by the double pointer mat with
 * `rows` rows and `cols` columns. You should also allocate memory for the data array
 * and initialize all entries to be zeros. Remember to set all fieds of the matrix struct.
 * `parent` should be set to NULL to indicate that this matrix is not a slice.
 * You should return -1 if either `rows` or `cols` or both have invalid values, or if any
 * call to allocate memory in this function fails. If you don't set python error messages here upon
 * failure, then remember to set it in numc.c.
 * Return 0 upon success and non-zero upon failure.
 */
int allocate_matrix(matrix **mat, int rows, int cols) {
    /* TODO: YOUR CODE HERE */
    if (rows < 1 || cols < 1) return -1;

    matrix *m = malloc(sizeof(matrix));
    if (m == NULL) return -1;

    // alloc data mem
    m->data = malloc(rows * sizeof(double *));
    if (m->data == NULL) {
        free(m);
        return -1;
    }

    double *whole_mem = calloc(rows * cols, sizeof(double));
    if (whole_mem == NULL){ 
        free(m->data);
        free(m);
        return -1;
    }

    for (int i = 0; i < rows; i++){
        m->data[i] = whole_mem + i * cols; 
    }


    // alloc member
    m->rows = rows;
    m->cols = cols;
    m->is_1d = rows == 1 || cols == 1 ? 1 : 0;
    m->ref_cnt = 1;
    m->parent = NULL;

    *mat = m;
    return 0;
}

/*
 * Allocate space for a matrix struct pointed to by `mat` with `rows` rows and `cols` columns.
 * This is equivalent to setting the new matrix to be
 * from[row_offset:row_offset + rows, col_offset:col_offset + cols]
 * If you don't set python error messages here upon failure, then remember to set it in numc.c.
 * Return 0 upon success and non-zero upon failure.
 */
int allocate_matrix_ref(matrix **mat, matrix *from, int row_offset, int col_offset,
                        int rows, int cols) {
    /* TODO: YOUR CODE HERE */
    if (!from || rows <= 0 || cols <= 0 || row_offset < 0 || col_offset < 0) {
        return -1;
    }
    if (row_offset + rows > from->rows || col_offset + cols > from->cols) {
        return -1;
    }

    matrix *m = malloc(sizeof(matrix));
    if (m == NULL){
        return -1;
    }

    m->data = malloc(rows * sizeof(double *));
    if (m->data == NULL) {
        free(m);
        return -1;
    }
    // point to from 
    for (int i = 0; i < rows;i++){
        m->data[i] = from->data[i + row_offset] + col_offset;
    }

    m->rows = rows;
    m->cols = cols;
    m->is_1d = (rows == 1 || cols == 1) ? 1 : 0;
    m->ref_cnt = 1;

    //  updata root parent matrix member
    matrix *root = (from->parent == NULL) ?  from : from->parent;
    m->parent = root;
    root->ref_cnt += 1;

    // fin updata put to mat
    *mat = m;
    return 0;
}

/*
 * This function will be called automatically by Python when a numc matrix loses all of its
 * reference pointers.
 * You need to make sure that you only free `mat->data` if no other existing matrices are also
 * referring this data array.
 * See the spec for more information.
 */
void deallocate_matrix(matrix *mat) {
    /* TODO: YOUR CODE HERE */
    // can del A even if B is its slide, but need to keep mem 
    if (!mat) return;

    matrix *p = mat->parent;

    // slide
    if (p != NULL){
        free(mat->data);
        free(mat);
        deallocate_matrix(p);
    }

    // root
    if (p == NULL){
        mat->ref_cnt -= 1;
        if (mat->ref_cnt == 0){
            // clean whole matrix
            if(mat->data != NULL){
                free(mat->data[0]);
                free(mat->data);
            }
            free(mat);    
        }
    }
}

/*
 * Return the double value of the matrix at the given row and column.
 * You may assume `row` and `col` are valid.
 */
double get(matrix *mat, int row, int col) {
    /* TODO: YOUR CODE HERE */
    return mat->data[row][col];
}

/*
 * Set the value at the given row and column to val. You may assume `row` and
 * `col` are valid
 */
void set(matrix *mat, int row, int col, double val) {
    /* TODO: YOUR CODE HERE */
    mat->data[row][col] = val;
}

/*
 * Set all entries in mat to val
 */
void fill_matrix(matrix *mat, double val) {
    /* TODO: YOUR CODE HERE */
    if (!mat || mat->rows < 1 || mat->cols < 1) return ;

    for (int i = 0; i < mat->rows; i++){
        for (int j = 0; j < mat->cols; j++){
            mat->data[i][j] = val;
        }
    }
}

/*
 * Store the result of adding mat1 and mat2 to `result`.
 * Return 0 upon success and a nonzero value upon failure.
 */
int add_matrix(matrix *result, matrix *mat1, matrix *mat2) {
    /* TODO: YOUR CODE HERE */
    if(!result || !mat1 || !mat2) return -1;

    int rows = result->rows;
    int cols = result->cols;

    if (mat1->rows != rows || mat1->cols != cols ||
        mat2->rows != rows || mat2->cols != cols){
            return -1;
    }

    for (int i = 0; i < rows; i++){
        for (int j = 0; j < cols; j++){
            result->data[i][j] = mat1->data[i][j] + mat2->data[i][j];
        }
    }
    return 0;
}

/*
 * Store the result of subtracting mat2 from mat1 to `result`.
 * Return 0 upon success and a nonzero value upon failure.
 */
int sub_matrix(matrix *result, matrix *mat1, matrix *mat2) {
    /* TODO: YOUR CODE HERE */
        if(!result || !mat1 || !mat2) return -1;

    int rows = result->rows;
    int cols = result->cols;

    if (mat1->rows != rows || mat1->cols != cols ||
        mat2->rows != rows || mat2->cols != cols){
            return -1;
    }

    for (int i = 0; i < rows; i++){
        for (int j = 0; j < cols; j++){
            result->data[i][j] = mat1->data[i][j] - mat2->data[i][j];
        }
    }
    return 0;
}



/*
 * Store the result of multiplying mat1 and mat2 to `result`.
 * Return 0 upon success and a nonzero value upon failure.
 * Remember that matrix multiplication is not the same as multiplying individual elements.
 */
int mul_matrix(matrix *result, matrix *mat1, matrix *mat2) {
    /* TODO: YOUR CODE HERE */
    if(!result || !mat1 || !mat2) return -1;

    int M = mat1->rows;
    int N = mat1->cols;
    int K = mat2->cols;

    if (M < 1 || N < 1 || K < 1 || N != mat2->rows || M != result->rows || K != result->cols ){
            return -1;
    }

    for (int i = 0; i < M; i++){
        for (int j = 0; j < K; j++){
            double sum = 0.0;
            for (int k = 0; k < N; k++){
                sum += mat1->data[i][k] * mat2->data[k][j];
            }
            result->data[i][j] = sum;
        }
    }
    return 0;
}

/* assume valid dst and src */
static void copy_matrix(matrix *dst, matrix *src) {
    for (int i = 0; i < src->rows; i++) {
        for (int j = 0; j < src->cols; j++) {
            dst->data[i][j] = src->data[i][j];
        }
    }
}

/*
 * Store the result of raising mat to the (pow)th power to `result`.
 * Return 0 upon success and a nonzero value upon failure.
 * Remember that pow is defined with matrix multiplication, not element-wise multiplication.
 */
int pow_matrix(matrix *result, matrix *mat, int pow) {
    /* TODO: YOUR CODE HERE */
    if (!result || !mat || pow < 0) return -1;
    
    // pow = 0  but non square 
    if (mat->rows < 1 || mat->rows != mat->cols ||
        result->rows != mat->rows || result->cols != mat->cols) {
        return -1;
    }

    int rows = mat->rows;
    int cols = mat->cols;

    // identity I
    if (pow == 0) {
        fill_matrix(result, 0.0);
        for (int i = 0; i < cols; i++){
            set(result, i, i, 1.0);
        }
        return 0;
    }

    // 3 ptr for swap and power calc
    matrix *base = NULL, *tmp = NULL, *acc = NULL;
    if (allocate_matrix(&base, rows, cols) != 0) return -1;
    if (allocate_matrix(&tmp, rows, cols) != 0) {
        deallocate_matrix(base);
        return -1;
    }
    if (allocate_matrix(&acc, rows, cols) != 0) {
        deallocate_matrix(base);
        deallocate_matrix(tmp);
        return -1;
    }

    // copy mat to base
    copy_matrix(base, mat);

    // identity I
    fill_matrix(acc, 0.0);
    for (int i = 0; i < cols; i++){
        set(acc, i, i, 1.0);
    }
    


    while(pow > 0){
        if(pow % 2 == 1){
            mul_matrix(tmp, acc, base);
            // add result
            matrix *swap = acc;
            acc = tmp;
            tmp = swap;
        }
        pow /= 2;
        if (pow > 0){
            mul_matrix(tmp, base, base);
            // base*base
            matrix *swap = base;
            base = tmp;
            tmp = swap;
        }
    }
    copy_matrix(result, acc);
    deallocate_matrix(base);
    deallocate_matrix(tmp);
    deallocate_matrix(acc);
    return 0;
}

/*
 * Store the result of element-wise negating mat's entries to `result`.
 * Return 0 upon success and a nonzero value upon failure.
 */
int neg_matrix(matrix *result, matrix *mat) {
    /* TODO: YOUR CODE HERE */
    if (!result || !mat || mat->cols != result->cols || mat->rows != result->rows ||
        result->rows < 1 || result->cols < 1) return -1;

    for(int i = 0; i < mat->rows; i++){
        for (int j = 0; j < mat->cols; j++){
            result->data[i][j] = -mat->data[i][j]; 
        }
    }
    return 0;
}

/*
 * Store the result of taking the absolute value element-wise to `result`.
 * Return 0 upon success and a nonzero value upon failure.
 */
int abs_matrix(matrix *result, matrix *mat) {
    /* TODO: YOUR CODE HERE */
    if (!result || !mat || mat->cols != result->cols || mat->rows != result->rows ||
        result->rows < 1 || result->cols < 1) return -1;

    for(int i = 0; i < mat->rows; i++){
        for (int j = 0; j < mat->cols; j++){
            result->data[i][j] = fabs(mat->data[i][j]); 
        }
    }
    return 0;
}

