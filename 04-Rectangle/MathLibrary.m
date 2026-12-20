#import "MathLibrary.h"

@implementation MathLibrary

@end

matrix_float4x4 identity(void)
{
    vector_float4 X = { 1, 0, 0, 0 };
    vector_float4 Y = { 0, 1, 0, 0 };
    vector_float4 Z = { 0, 0, 1, 0 };
    vector_float4 W = { 0, 0, 0, 1 };

    matrix_float4x4 identity = { X, Y, Z, W };

    return identity;
}

matrix_float4x4 rotation(float angle, vector_float3 axis)
{
    float c = cos(angle);
    float s = sin(angle);

    vector_float4 X;
    X.x = axis.x * axis.x + (1 - axis.x * axis.x) * c;
    X.y = axis.x * axis.y * (1 - c) - axis.z*s;
    X.z = axis.x * axis.z * (1 - c) + axis.y * s;
    X.w = 0.0;

    vector_float4 Y;
    Y.x = axis.x * axis.y * (1 - c) + axis.z * s;
    Y.y = axis.y * axis.y + (1 - axis.y * axis.y) * c;
    Y.z = axis.y * axis.z * (1 - c) - axis.x * s;
    Y.w = 0.0;

    vector_float4 Z;
    Z.x = axis.x * axis.z * (1 - c) - axis.y * s;
    Z.y = axis.y * axis.z * (1 - c) + axis.x * s;
    Z.z = axis.z * axis.z + (1 - axis.z * axis.z) * c;
    Z.w = 0.0;

    vector_float4 W;
    W.x = 0.0;
    W.y = 0.0;
    W.z = 0.0;
    W.w = 1.0;

    matrix_float4x4 mat = { X, Y, Z, W };
    return mat;
}

matrix_float4x4 translation(vector_float3 t) __attribute((overloadable))
{
    vector_float4 X = { 1, 0, 0, 0 };
    vector_float4 Y = { 0, 1, 0, 0 };
    vector_float4 Z = { 0, 0, 1, 0 };
    vector_float4 W = { t.x, t.y, t.z, 1 };

    matrix_float4x4 mat = { X, Y, Z, W };

    return mat;
}

matrix_float4x4 scale(vector_float3 s) __attribute((overloadable))
{
    vector_float4 X = { s.x,   0,   0, 0 };
    vector_float4 Y = {   0, s.y,   0, 0 };
    vector_float4 Z = {   0,   0, s.z, 0 };
    vector_float4 W = {   0,   0,   0, 1 };

    matrix_float4x4 mat = { X, Y, Z, W };

    return mat;
}

matrix_float4x4 uniform_scale(float s)
{
    vector_float4 X = { s, 0, 0, 0 };
    vector_float4 Y = { 0, s, 0, 0 };
    vector_float4 Z = { 0, 0, s, 0 };
    vector_float4 W = { 0, 0, 0, 1 };

    matrix_float4x4 mat = { X, Y, Z, W };

    return mat;
}

matrix_float4x4 perspective_projection(float fovy, float aspect, float near, float far)
{
    float yScale = 1 / tan(fovy * 0.5);
    float xScale = yScale / aspect;
    float zRange = far - near;
    float zScale = -(far + near) / zRange;
    float wzScale = -2 * far * near / zRange;

    vector_float4 P = { xScale, 0, 0, 0 };
    vector_float4 Q = { 0, yScale, 0, 0 };
    vector_float4 R = { 0, 0, zScale, -1 };
    vector_float4 S = { 0, 0, wzScale, 0 };

    matrix_float4x4 mat = { P, Q, R, S };
    return mat;
}

// Metal-native right-handed perspective ( NDC z in [ 0, +1 ], +Y up ).
// Camera looks down -Z ( same right-handed convention the Vulkan reference used with its
// glm::translate( ..., -60 ) model push ). Because Metal's NDC +Y is already up, we do NOT
// negate the [1][1] element the way the Vulkan reference did for Vulkan's flipped clip space.
matrix_float4x4 metal_perspective_projection(float fovy, float aspect, float near, float far)
{
    float yScale = 1 / tan(fovy * 0.5);
    float xScale = yScale / aspect;
    float zScale = far / (near - far); // maps view z in [ -near, -far ] to NDC z in [ 0, +1 ]

    vector_float4 P = { xScale, 0, 0, 0 };
    vector_float4 Q = { 0, yScale, 0, 0 };
    vector_float4 R = { 0, 0, zScale, -1 };
    vector_float4 S = { 0, 0, zScale * near, 0 };

    matrix_float4x4 mat = { P, Q, R, S };
    return mat;
}

matrix_float3x3 extract_linear(matrix_float4x4 m)
{
    vector_float3 X = m.columns[0].xyz;
    vector_float3 Y = m.columns[1].xyz;
    vector_float3 Z = m.columns[2].xyz;
    matrix_float3x3 l = { X, Y, Z };
    return l;
}

matrix_float3x3 upper_left3x3(matrix_float4x4 mat4x4)
{
    matrix_float3x3 mat3x3 = { mat4x4.columns[0].xyz, mat4x4.columns[1].xyz, mat4x4.columns[2].xyz };
    return mat3x3;
}

matrix_float4x4 orthographic_projection(float left, float right, float top, float bottom)
{
    float near = 0;
    float far = 1;

    float sx = 2 / (right - left);
    float sy = 2 / (top - bottom);
    float sz = 1 / (far - near);
    float tx = (right + left) / (left - right);
    float ty = (top + bottom) / (bottom - top);
    float tz = near / (far - near);

    vector_float4 P = { sx,  0,  0, 0 };
    vector_float4 Q = {  0, sy,  0, 0 };
    vector_float4 R = {  0,  0, sz, 0 };
    vector_float4 S = { tx, ty, tz,  1 };

    matrix_float4x4 mat = { P, Q, R, S };
    return mat;
}

float random_float(float min, float max)
{
    return min + (arc4random() / (float)UINT32_MAX) * (max - min);
}

vector_float3 orthogonal(vector_float3 v)
{
    // This algorithm is due to Sam Hocevar.
    return fabs(v.x) > fabs(v.z) ? (vector_float3){ -v.y, v.x, 0.0 } : (vector_float3) { 0.0, -v.z, v.y };
}
