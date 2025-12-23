// ============================================================================
// Godot 4.5 像素画专用玻璃着色器
// 特点：强制使用纹理Alpha，优化像素画显示
// ============================================================================

shader_type canvas_item;

// 渲染模式：像素画必须禁用过滤
render_mode blend_mix, unshaded; // unshaded避免光照影响像素画

// 屏幕纹理
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

// ---------- 核心参数 ----------
uniform vec4 glass_color : source_color = vec4(0.85, 0.92, 0.98, 0.6); // Alpha调高到0.6
uniform float opacity_multiplier : hint_range(0.0, 1.0, 0.01) = 1.0; // 透明度乘数

void fragment() {
    // 读取像素画纹理（包含Alpha通道）
    vec4 albedo = texture(TEXTURE, UV);
    
    // ============================================================================
    // ✅ 像素画关键：强制使用纹理的Alpha值
    // 如果albedo.a是0(透明)，最终输出就是透明
    // 如果albedo.a是1(实心)，最终输出就是玻璃
    // ============================================================================
    float alpha = albedo.a * opacity_multiplier;
    
    // 读取背景（用于折射）
    vec3 background_color = texture(screen_texture, SCREEN_UV).rgb;
    
    // 简单混合：玻璃颜色 + 背景
    vec3 final_color = mix(
        background_color,
        glass_color.rgb,
        glass_color.a * alpha // 玻璃自身的透明度
    );
    
    // 输出：强制保留纹理的Alpha
    COLOR = vec4(final_color, alpha);
}