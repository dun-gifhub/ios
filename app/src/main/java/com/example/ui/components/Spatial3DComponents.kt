package com.example.ui.components

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/**
 * 3D Spatial Card:
 * Minimalist container with chamfered specular edge lighting,
 * subtle volumetric background depth gradient, and ambient shadow.
 */
@Composable
fun Spatial3DCard(
    modifier: Modifier = Modifier,
    cornerRadius: Dp = 22.dp,
    elevation: Dp = 6.dp,
    borderColor: Color = Color.White.copy(alpha = 0.15f),
    content: @Composable BoxScope.() -> Unit
) {
    val isDark = MaterialTheme.colorScheme.surface.red < 0.5f

    val topLight = if (isDark) Color.White.copy(alpha = 0.16f) else Color.White.copy(alpha = 0.9f)
    val bottomShadow = if (isDark) Color.Black.copy(alpha = 0.45f) else Color.Black.copy(alpha = 0.08f)

    val backgroundBrush = if (isDark) {
        Brush.verticalGradient(
            colors = listOf(
                Color(0xFF223047),
                Color(0xFF162032),
                Color(0xFF0F1726)
            )
        )
    } else {
        Brush.verticalGradient(
            colors = listOf(
                Color(0xFFFFFFFF),
                Color(0xFFF9FAFB),
                Color(0xFFF0F3F7)
            )
        )
    }

    val bevelBorder = Brush.linearGradient(
        colors = listOf(topLight, borderColor, bottomShadow),
        start = Offset(0f, 0f),
        end = Offset(400f, 600f)
    )

    Box(
        modifier = modifier
            .shadow(
                elevation = elevation,
                shape = RoundedCornerShape(cornerRadius),
                ambientColor = if (isDark) Color(0xFF00E5FF).copy(alpha = 0.1f) else Color.Black.copy(alpha = 0.06f),
                spotColor = if (isDark) Color.Black.copy(alpha = 0.6f) else Color.Black.copy(alpha = 0.12f)
            )
            .clip(RoundedCornerShape(cornerRadius))
            .background(backgroundBrush)
            .border(BorderStroke(1.dp, bevelBorder), RoundedCornerShape(cornerRadius))
    ) {
        content()
    }
}

/**
 * 3D Volumetric Sphere Orb:
 * Rendered with radial highlight, specular reflection point, and contact ambient drop shadow.
 */
@Composable
fun Spatial3DSphereOrb(
    modifier: Modifier = Modifier,
    size: Dp = 28.dp,
    baseColor: Color = Color(0xFF10B981),
    isPulsing: Boolean = true
) {
    val infiniteTransition = rememberInfiniteTransition(label = "orb_pulse")
    val pulseScale by if (isPulsing) {
        infiniteTransition.animateFloat(
            initialValue = 1.0f,
            targetValue = 1.15f,
            animationSpec = infiniteRepeatable(
                animation = tween(1400, easing = FastOutSlowInEasing),
                repeatMode = RepeatMode.Reverse
            ),
            label = "pulse_scale"
        )
    } else {
        androidx.compose.runtime.remember { androidx.compose.runtime.mutableFloatStateOf(1f) }
    }

    val glowAlpha by if (isPulsing) {
        infiniteTransition.animateFloat(
            initialValue = 0.25f,
            targetValue = 0.6f,
            animationSpec = infiniteRepeatable(
                animation = tween(1400, easing = FastOutSlowInEasing),
                repeatMode = RepeatMode.Reverse
            ),
            label = "glow_alpha"
        )
    } else {
        androidx.compose.runtime.remember { androidx.compose.runtime.mutableFloatStateOf(0.3f) }
    }

    Canvas(modifier = modifier.size(size)) {
        val w = this.size.width
        val h = this.size.height
        val radius = (w / 2f) * 0.78f

        val center = Offset(w / 2f, h / 2f)

        // 1. Soft 3D Contact Shadow underneath
        drawOval(
            color = Color.Black.copy(alpha = 0.25f),
            topLeft = Offset(center.x - radius * 0.8f, center.y + radius * 0.4f),
            size = Size(radius * 1.6f, radius * 0.6f)
        )

        // 2. Ambient outer halo glow
        drawCircle(
            brush = Brush.radialGradient(
                colors = listOf(baseColor.copy(alpha = glowAlpha), Color.Transparent),
                center = center,
                radius = radius * 1.5f * pulseScale
            ),
            radius = radius * 1.4f * pulseScale,
            center = center
        )

        // 3. Volumetric 3D Sphere body
        val lightPoint = Offset(center.x - radius * 0.32f, center.y - radius * 0.32f)
        drawCircle(
            brush = Brush.radialGradient(
                colors = listOf(
                    Color.White.copy(alpha = 0.95f),
                    baseColor.copy(alpha = 0.95f),
                    baseColor.copy(alpha = 0.8f),
                    Color(
                        red = (baseColor.red * 0.35f),
                        green = (baseColor.green * 0.35f),
                        blue = (baseColor.blue * 0.35f),
                        alpha = 1f
                    )
                ),
                center = lightPoint,
                radius = radius * 1.25f
            ),
            radius = radius,
            center = center
        )

        // 4. Sharp specular highlight on top
        drawCircle(
            color = Color.White.copy(alpha = 0.85f),
            radius = radius * 0.22f,
            center = Offset(center.x - radius * 0.35f, center.y - radius * 0.35f)
        )
    }
}

/**
 * 3D Cylindrical Battery Cell:
 * Rendered with horizontal cylindrical curvature, liquid energy cylinder,
 * glass specular glare lines, and glowing terminal.
 */
@Composable
fun Spatial3DCylinderBattery(
    batteryLevel: Int,
    isCharging: Boolean,
    modifier: Modifier = Modifier
) {
    val level = batteryLevel.coerceIn(0, 100)
    val color = when {
        isCharging -> Color(0xFF38BDF8)
        level <= 20 -> Color(0xFFEF4444)
        level <= 45 -> Color(0xFFF59E0B)
        else -> Color(0xFF10B981)
    }

    val infiniteTransition = rememberInfiniteTransition(label = "charge_shimmer")
    val shimmerOffset by if (isCharging) {
        infiniteTransition.animateFloat(
            initialValue = 0f,
            targetValue = 1f,
            animationSpec = infiniteRepeatable(
                animation = tween(1600, easing = LinearEasing),
                repeatMode = RepeatMode.Restart
            ),
            label = "shimmer_offset"
        )
    } else {
        androidx.compose.runtime.remember { androidx.compose.runtime.mutableFloatStateOf(0f) }
    }

    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(44.dp)
            .padding(vertical = 4.dp),
        contentAlignment = Alignment.CenterStart
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val w = size.width
            val h = size.height
            val tipW = 8.dp.toPx()
            val cellW = w - tipW - 4.dp.toPx()
            val radius = h / 2f

            // 1. Drop shadow behind the 3D cylinder
            drawRoundRect(
                color = Color.Black.copy(alpha = 0.18f),
                topLeft = Offset(2.dp.toPx(), 4.dp.toPx()),
                size = Size(cellW, h),
                cornerRadius = androidx.compose.ui.geometry.CornerRadius(radius, radius)
            )

            // 2. Battery Chamber Outer Hull (Dark 3D metallic-glass groove)
            drawRoundRect(
                brush = Brush.verticalGradient(
                    colors = listOf(
                        Color(0xFF0B1322),
                        Color(0xFF1E293B),
                        Color(0xFF0F172A)
                    )
                ),
                topLeft = Offset(0f, 0f),
                size = Size(cellW, h),
                cornerRadius = androidx.compose.ui.geometry.CornerRadius(radius, radius)
            )

            // Positive terminal knob (3D pill cap on the right)
            val capH = h * 0.45f
            val capTop = (h - capH) / 2f
            drawRoundRect(
                brush = Brush.verticalGradient(
                    colors = listOf(
                        Color(0xFF94A3B8),
                        Color(0xFF475569),
                        Color(0xFF1E293B)
                    )
                ),
                topLeft = Offset(cellW + 2.dp.toPx(), capTop),
                size = Size(tipW, capH),
                cornerRadius = androidx.compose.ui.geometry.CornerRadius(4.dp.toPx(), 4.dp.toPx())
            )

            // 3. Volumetric liquid fill inside the cylinder
            val pad = 3.5.dp.toPx()
            val innerW = (cellW - pad * 2f) * (level / 100f)
            val innerH = h - pad * 2f
            val innerRadius = innerH / 2f

            if (innerW > 0f) {
                // Volumetric cylindrical shading (top highlight, deep center/lower)
                val fillBrush = Brush.verticalGradient(
                    colors = listOf(
                        Color.White.copy(alpha = 0.7f),
                        color.copy(alpha = 0.95f),
                        color,
                        Color(
                            red = (color.red * 0.5f),
                            green = (color.green * 0.5f),
                            blue = (color.blue * 0.5f),
                            alpha = 1f
                        )
                    ),
                    startY = pad,
                    endY = pad + innerH
                )

                drawRoundRect(
                    brush = fillBrush,
                    topLeft = Offset(pad, pad),
                    size = Size(innerW, innerH),
                    cornerRadius = androidx.compose.ui.geometry.CornerRadius(innerRadius, innerRadius)
                )

                // If charging, animate a 3D energy wave pulse
                if (isCharging) {
                    val waveX = pad + (innerW * shimmerOffset)
                    drawCircle(
                        color = Color.White.copy(alpha = 0.45f),
                        radius = innerH * 0.6f,
                        center = Offset(waveX.coerceIn(pad, pad + innerW), pad + innerH / 2f)
                    )
                }
            }

            // 4. Glass reflection glare (Top specular strip for 3D realism)
            val glarePath = Path().apply {
                moveTo(radius, pad + 1.dp.toPx())
                lineTo(cellW - radius, pad + 1.dp.toPx())
            }
            drawPath(
                path = glarePath,
                color = Color.White.copy(alpha = 0.4f),
                style = Stroke(width = 1.5.dp.toPx())
            )

            // 5. Outer Chamfer Rim / Border
            drawRoundRect(
                brush = Brush.verticalGradient(
                    colors = listOf(
                        Color.White.copy(alpha = 0.35f),
                        Color.Transparent,
                        Color.Black.copy(alpha = 0.4f)
                    )
                ),
                topLeft = Offset(0f, 0f),
                size = Size(cellW, h),
                cornerRadius = androidx.compose.ui.geometry.CornerRadius(radius, radius),
                style = Stroke(width = 1.dp.toPx())
            )
        }
    }
}

/**
 * 3D Spatial Metric Capsule:
 * Minimalist card with 3D tactile icon pedestal and clean high-contrast metric value.
 */
@Composable
fun Spatial3DMetricCard(
    modifier: Modifier = Modifier,
    title: String,
    value: String,
    subtitle: String? = null,
    icon: ImageVector,
    accentColor: Color = MaterialTheme.colorScheme.primary,
    onClick: (() -> Unit)? = null
) {
    Spatial3DCard(
        modifier = modifier.then(
            if (onClick != null) Modifier.clickable { onClick() } else Modifier
        ),
        cornerRadius = 20.dp,
        elevation = 5.dp
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(18.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                // 3D tactile icon pedestal
                Box(
                    modifier = Modifier
                        .size(42.dp)
                        .shadow(
                            elevation = 4.dp,
                            shape = RoundedCornerShape(13.dp),
                            ambientColor = accentColor.copy(alpha = 0.2f),
                            spotColor = Color.Black.copy(alpha = 0.25f)
                        )
                        .clip(RoundedCornerShape(13.dp))
                        .background(
                            Brush.verticalGradient(
                                colors = listOf(
                                    accentColor.copy(alpha = 0.3f),
                                    accentColor.copy(alpha = 0.12f),
                                    Color.Black.copy(alpha = 0.2f)
                                )
                            )
                        )
                        .border(
                            1.dp,
                            Brush.verticalGradient(
                                listOf(Color.White.copy(alpha = 0.4f), Color.Transparent)
                            ),
                            RoundedCornerShape(13.dp)
                        ),
                    contentAlignment = Alignment.Center
                ) {
                    androidx.compose.material3.Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = accentColor,
                        modifier = Modifier.size(22.dp)
                    )
                }

                Spacer(modifier = Modifier.width(12.dp))

                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = title.uppercase(),
                        style = MaterialTheme.typography.labelSmall.copy(
                            letterSpacing = 1.2.sp,
                            fontWeight = FontWeight.Bold
                        ),
                        color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.8f)
                    )
                    Text(
                        text = value,
                        style = MaterialTheme.typography.titleMedium.copy(
                            fontWeight = FontWeight.ExtraBold,
                            fontSize = 17.sp
                        ),
                        color = MaterialTheme.colorScheme.onSurface
                    )
                }
            }

            if (!subtitle.isNullOrBlank()) {
                Spacer(modifier = Modifier.height(10.dp))
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
    }
}

/**
 * 3D Spatial Radar Grid:
 * An isometric perspective radar grid with concentric depth ellipses
 * and scanning sweep for GPS location visualization.
 */
@Composable
fun Spatial3DRadarGrid(
    modifier: Modifier = Modifier,
    hasLocation: Boolean,
    accuracy: Float? = null
) {
    val infiniteTransition = rememberInfiniteTransition(label = "radar_sweep")
    val sweepAngle by infiniteTransition.animateFloat(
        initialValue = 0f,
        targetValue = 360f,
        animationSpec = infiniteRepeatable(
            animation = tween(3600, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "sweep_angle"
    )

    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(180.dp)
            .graphicsLayer {
                // Perspective 3D spatial tilt
                rotationX = 28f
                cameraDistance = 12f * density
            },
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val w = size.width
            val h = size.height
            val center = Offset(w / 2f, h / 2f)
            val rx = w * 0.44f
            val ry = h * 0.44f

            // Concentric 3D rings
            listOf(1.0f, 0.72f, 0.45f, 0.2f).forEach { scale ->
                drawOval(
                    color = Color(0xFF00E5FF).copy(alpha = 0.2f * scale),
                    topLeft = Offset(center.x - rx * scale, center.y - ry * scale),
                    size = Size(rx * 2f * scale, ry * 2f * scale),
                    style = Stroke(width = 1.2.dp.toPx())
                )
            }

            // Crosshair lines
            drawLine(
                color = Color(0xFF00E5FF).copy(alpha = 0.25f),
                start = Offset(center.x - rx, center.y),
                end = Offset(center.x + rx, center.y),
                strokeWidth = 1.dp.toPx()
            )
            drawLine(
                color = Color(0xFF00E5FF).copy(alpha = 0.25f),
                start = Offset(center.x, center.y - ry),
                end = Offset(center.x, center.y + ry),
                strokeWidth = 1.dp.toPx()
            )

            // Scanning sweep line
            val rad = Math.toRadians(sweepAngle.toDouble())
            val targetX = center.x + (rx * Math.cos(rad)).toFloat()
            val targetY = center.y + (ry * Math.sin(rad)).toFloat()
            drawLine(
                brush = Brush.linearGradient(
                    colors = listOf(Color(0xFF00E5FF), Color.Transparent),
                    start = center,
                    end = Offset(targetX, targetY)
                ),
                start = center,
                end = Offset(targetX, targetY),
                strokeWidth = 2.dp.toPx()
            )

            // Center target node (3D beacon)
            val beaconColor = if (hasLocation) Color(0xFF10B981) else Color(0xFFEF4444)
            drawCircle(
                color = beaconColor,
                radius = 6.dp.toPx(),
                center = center
            )
            drawCircle(
                color = Color.White,
                radius = 2.5.dp.toPx(),
                center = center
            )
        }
    }
}
