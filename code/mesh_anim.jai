/*
Project: Loam
File: mesh_anim.jai
Author: Brock Salmon
Created: 03NOV2026
*/

JointSampleCollection :: struct {
    using samples : [..] JointSample;
    sampleIndex : s64;
}

JointSample :: struct {
    time : float64;

    position : Vector3;
    rotation : Quaternion;
    scale    : Vector3;
}

Joint :: struct {
    parent : *Joint;

    transformLocal   : Matrix4;
    transformInverse : Matrix4;
    transformModel   : Matrix4;
}

Skeleton :: Table(string, Joint);

Animation :: struct {
    skeleton : *Skeleton;
    
    samples : [..] JointSampleCollection;
    
    elapsed : float64;
    length  : float64;
    loop : bool;
}

make_animation :: (name : string, loop : bool) -> *Animation {
    
}


AnimationState :: struct {
    activeAnimations : [..] *Animation;
}

update_animations :: (state : *AnimationState) {
    
}

