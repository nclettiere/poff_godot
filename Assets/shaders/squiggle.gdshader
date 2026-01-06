shader_type spatial;

render_mode unshaded,                   // No lighting (common for sprites; remove if lighting is desired)
             blend_mix,                  // Standard alpha blending
             cull_disabled,              // Render both sides (useful for billboards)
             depth_draw_opaque,          // Adjust based on needs
             depth_prepass_alpha;        // Helps with alpha sorting

group_uniforms Squiggle;

uniform vec2 scale = vec2(1.0);
uniform float strength : hint_range(0.0, 5.0) = 1.0;
uniform float fps : hint_range(1.0, 30.0) = 6.0;
uniform sampler2D noise : filter_linear, repeat_enable;

// Manually reference the Sprite3D's texture (set this in shader params to match the node's Texture)
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;

group_uniforms;

varying vec4 v_modulate;
varying vec2 v_noise_uv;

void vertex() {
    // Pass modulation (vertex color, e.g., from node modulate or vertex colors)
    v_modulate = COLOR;
    
    // Calculate noise UV in world space (XZ plane, assuming typical Sprite3D orientation)
    // Adjust axes if your sprites face differently (e.g., swap x/z)
    vec3 world_pos = NODE_POSITION_WORLD.xyz;
    vec2 world_xz = world_pos.xz;
    
    // Scale-independent, pattern attached to object position
    float noise_tex_size = float(textureSize(noise, 0).x); // Assuming square noise texture
    v_noise_uv = (world_xz) / (vec2(noise_tex_size) * scale);
}

void fragment() {
    vec2 offset_multiplier = vec2(PI, E);
    vec2 noise_offset = vec2(floor(TIME * fps)) * offset_multiplier;
    
    float noise_sample = texture(noise, v_noise_uv + noise_offset).r * 4.0 * PI;
    vec2 direction = vec2(cos(noise_sample), sin(noise_sample));
    
    // Apply distortion to UV
    vec2 squiggle_uv = UV + direction * strength * 0.005;
	
    // Flip horizontally on X-axis
    squiggle_uv.x = 1.0 - squiggle_uv.x;
    
    // Sample the sprite texture and apply modulation
    vec4 tex_color = texture(albedo_tex, squiggle_uv);
    ALBEDO = tex_color.rgb * v_modulate.rgb;
    ALPHA = tex_color.a * v_modulate.a;
}