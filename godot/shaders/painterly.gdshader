// Filtre pictural de l'incrustation (docs/jeu/conception.md §7.4) : Kuwahara à 4 secteurs qui aplatit la 3D en
// touches, léger glissement de teinte vers la palette de la scène, alpha conservé (le fond peint passe autour).
// Appliqué à une image fixe rendue une seule fois : le coût est celui d'un dessin de TextureRect.
shader_type canvas_item;

uniform int radius : hint_range(1, 6) = 3;
uniform vec4 tint : source_color = vec4(0.95, 0.90, 0.78, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0) = 0.18;
uniform float saturation : hint_range(0.0, 1.5) = 0.85;

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 m0 = vec4(0.0); vec4 m1 = vec4(0.0); vec4 m2 = vec4(0.0); vec4 m3 = vec4(0.0);
	vec3 s0 = vec3(0.0); vec3 s1 = vec3(0.0); vec3 s2 = vec3(0.0); vec3 s3 = vec3(0.0);
	for (int j = -radius; j <= radius; j++) {
		for (int i = -radius; i <= radius; i++) {
			vec4 c = texture(TEXTURE, UV + vec2(float(i), float(j)) * px);
			// Prémultiplié : les bords transparents ne virent pas au noir.
			vec4 p = vec4(c.rgb * c.a, c.a);
			vec3 q = p.rgb * p.rgb;
			if (i <= 0 && j <= 0) { m0 += p; s0 += q; }
			if (i >= 0 && j <= 0) { m1 += p; s1 += q; }
			if (i <= 0 && j >= 0) { m2 += p; s2 += q; }
			if (i >= 0 && j >= 0) { m3 += p; s3 += q; }
		}
	}
	float n = float((radius + 1) * (radius + 1));
	vec4 col = m0 / n;
	vec3 mean = m0.rgb / n;
	vec3 v3 = abs(s0 / n - mean * mean);
	float best = v3.r + v3.g + v3.b;
	mean = m1.rgb / n; v3 = abs(s1 / n - mean * mean);
	if (v3.r + v3.g + v3.b < best) { best = v3.r + v3.g + v3.b; col = m1 / n; }
	mean = m2.rgb / n; v3 = abs(s2 / n - mean * mean);
	if (v3.r + v3.g + v3.b < best) { best = v3.r + v3.g + v3.b; col = m2 / n; }
	mean = m3.rgb / n; v3 = abs(s3 / n - mean * mean);
	if (v3.r + v3.g + v3.b < best) { best = v3.r + v3.g + v3.b; col = m3 / n; }
	// Les rameaux fins (un ou deux pixels) ne doivent pas disparaître dans la moyenne : l'alpha garde le plus
	// couvrant du secteur choisi et du texel d'origine.
	vec4 c0 = texture(TEXTURE, UV);
	col.a = max(col.a, c0.a);
	vec3 rgb = col.a > 0.001 ? (m0.a + m1.a + m2.a + m3.a > 0.0 ? col.rgb / max(col.a, 0.001) : c0.rgb) : vec3(0.0);
	if (c0.a > 0.5 && dot(abs(rgb - c0.rgb), vec3(1.0)) > 0.6) { rgb = c0.rgb; }
	float l = dot(rgb, vec3(0.299, 0.587, 0.114));
	rgb = mix(vec3(l), rgb, saturation);
	rgb = mix(rgb, rgb * tint.rgb * 1.08, tint_amount);
	COLOR = vec4(rgb, smoothstep(0.02, 0.35, col.a)) * COLOR;
}
