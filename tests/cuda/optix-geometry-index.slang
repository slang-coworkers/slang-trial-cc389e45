// `GeometryIndex()` and its GLSL spelling `gl_GeometryIndexEXT` are available in the OptiX
// intersection, any-hit and closest-hit stages, and lower to `optixGetSbtGASIndex()`.

//TEST:SIMPLE(filecheck=CHECK): -target cuda
//TEST:SIMPLE(filecheck=GLSL): -target cuda -DUSE_GLSL_SPELLING
//TEST:SIMPLE(filecheck=PTX): -target ptx

// PTX-COUNT-3: _optix_read_sbt_gas_idx

struct Payload
{
    uint geometryIndex;
};

struct Attributes
{
    uint geometryIndex;
};

#ifdef USE_GLSL_SPELLING
import glsl;
#define GEOMETRY_INDEX gl_GeometryIndexEXT
#else
#define GEOMETRY_INDEX GeometryIndex()
#endif

// GLSL: gl_GeometryIndexEXT_get{{.*}}()
// GLSL-NOT: __global__
// GLSL: optixGetSbtGASIndex()

// CHECK-LABEL: __intersection__intersectionMain
// CHECK: optixGetSbtGASIndex()
// GLSL-LABEL: __intersection__intersectionMain
// GLSL: gl_GeometryIndexEXT_get
[shader("intersection")]
void intersectionMain()
{
    Attributes attributes;
    attributes.geometryIndex = GEOMETRY_INDEX;
    ReportHit(0.0, 0, attributes);
}

// CHECK-LABEL: __anyhit__anyHitMain
// CHECK: optixGetSbtGASIndex()
// GLSL-LABEL: __anyhit__anyHitMain
// GLSL: gl_GeometryIndexEXT_get
[shader("anyhit")]
void anyHitMain(inout Payload payload, BuiltInTriangleIntersectionAttributes attributes)
{
    if (GEOMETRY_INDEX != 0)
        IgnoreHit();
}

// CHECK-LABEL: __closesthit__closestHitMain
// CHECK: optixGetSbtGASIndex()
// GLSL-LABEL: __closesthit__closestHitMain
// GLSL: gl_GeometryIndexEXT_get
[shader("closesthit")]
void closestHitMain(inout Payload payload, BuiltInTriangleIntersectionAttributes attributes)
{
    payload.geometryIndex = GEOMETRY_INDEX;
}
