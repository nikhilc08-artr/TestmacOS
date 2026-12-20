#import <Foundation/Foundation.h>

#import <simd/simd.h> // for all 'matrix' related data types

@interface MathLibrary : NSObject

@end

// Returns the identity matrix
matrix_float4x4 identity(void);

// Builds a translation matrix that translates by the supplied vector
matrix_float4x4 translation(vector_float3 t) __attribute((overloadable));

// Builds a scale matrix that non-uniformly scales as per given axis vector
matrix_float4x4 scale(vector_float3 s) __attribute((overloadable));

// Builds a scale matrix that uniformly scales all axes by the supplied factor
matrix_float4x4 uniform_scale(float scale);

// Builds a rotation matrix that rotates about the supplied axis by an
// angle (given in radians). The axis should be normalized.
matrix_float4x4 rotation(float angle, vector_float3 axis);

// Builds a symmetric perspective projection matrix with the supplied aspect ratio,
// vertical field of view (in radians), and near and far distances.
// NOTE : This is the OpenGL-style projection ( NDC z in [ -1, +1 ] ). For Metal, use
// metal_perspective_projection() below instead.
matrix_float4x4 perspective_projection(float fovy, float aspect, float near, float far);

// Metal-native right-handed perspective projection : NDC z in [ 0, +1 ] ( Metal / D3D
// convention ) and NDC +Y up ( so no Vulkan-style [1][1] negation is needed ). This is the
// Metal counterpart of the Vulkan reference's glm::perspective() + inverted-Y trick.
matrix_float4x4 metal_perspective_projection(float fovy, float aspect, float near, float far);

// Extracts the linear (upper left 3x3) portion of a matrix. The returned matrix has its
// right-most column and row = [ 0 0 0 1 ].
matrix_float3x3 extract_linear(matrix_float4x4 mat4x4);

matrix_float3x3 upper_left3x3(matrix_float4x4 mat4x4);

// Returns random float between min and max, inclusive
float random_float(float min, float max);

// Returns a vector that is orthogonal to the input vector
vector_float3 orthogonal(vector_float3 v);

// Returns the matrix that performs an off-centered orthographic projection with the specified
// left, right, top and bottom clipping planes
matrix_float4x4 orthographic_projection(float left, float right, float top, float bottom);
