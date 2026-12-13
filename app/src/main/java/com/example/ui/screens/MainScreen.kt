package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.LocationOn
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.data.model.TelemetryState
import com.example.ui.MainUiState
import com.example.ui.components.Spatial3DSphereOrb
import com.example.ui.theme.StatusOnline

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MainScreen(
    uiState: MainUiState,
    telemetry: TelemetryState,
    onTabSelected: (Int) -> Unit,
    onToggleLocationSharing: (Boolean) -> Unit,
    onSyncNow: () -> Unit,
    onClearMessages: () -> Unit,
    onUpdateStudentProfile: (
        studentName: String,
        studentId: String,
        schoolName: String,
        grade: String,
        className: String,
        parentPhone: String,
        deviceName: String
    ) -> Unit = { _, _, _, _, _, _, _ -> }
) {
    val snackbarHostState = remember { SnackbarHostState() }

    LaunchedEffect(uiState.errorMessage) {
        uiState.errorMessage?.let { msg ->
            snackbarHostState.showSnackbar(msg)
            onClearMessages()
        }
    }

    LaunchedEffect(uiState.successMessage) {
        uiState.successMessage?.let { msg ->
            snackbarHostState.showSnackbar(msg)
            onClearMessages()
        }
    }

    Scaffold(
        contentWindowInsets = WindowInsets.safeDrawing,
        snackbarHost = { SnackbarHost(snackbarHostState) },
        topBar = {
            TopAppBar(
                title = {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Spatial3DSphereOrb(
                            size = 18.dp,
                            baseColor = if (telemetry.isCharging == true) Color(0xFF38BDF8) else StatusOnline,
                            isPulsing = true
                        )
                        Spacer(modifier = Modifier.width(10.dp))
                        Column {
                            Text(
                                text = if (uiState.selectedTab == 0) "DEVICE MONITOR" else "GPS SPATIAL RADAR",
                                style = MaterialTheme.typography.titleMedium.copy(
                                    fontWeight = FontWeight.Black,
                                    letterSpacing = 1.1.sp
                                ),
                                color = MaterialTheme.colorScheme.onSurface
                            )
                            Text(
                                text = if (uiState.selectedTab == 0) "Không gian giám sát thiết bị 3D" else "Không gian định vị ba chiều",
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.7f)
                            )
                        }
                    }
                },
                actions = {
                    if (uiState.selectedTab == 0) {
                        IconButton(
                            onClick = onSyncNow,
                            enabled = !uiState.isSyncingNow,
                            modifier = Modifier
                                .padding(end = 4.dp)
                                .shadow(4.dp, CircleShape)
                                .clip(CircleShape)
                                .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f))
                                .testTag("appbar_sync_button")
                        ) {
                            if (uiState.isSyncingNow) {
                                CircularProgressIndicator(
                                    modifier = Modifier.size(18.dp),
                                    strokeWidth = 2.dp,
                                    color = MaterialTheme.colorScheme.primary
                                )
                            } else {
                                Icon(
                                    Icons.Default.Refresh,
                                    contentDescription = "Đồng bộ",
                                    tint = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.size(20.dp)
                                )
                            }
                        }
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.background,
                    titleContentColor = MaterialTheme.colorScheme.onSurface
                )
            )
        },
        bottomBar = {
            // Minimalist 3D Spatial Floating Pill Navigation Bar
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .navigationBarsPadding()
                    .padding(horizontal = 24.dp, vertical = 12.dp),
                contentAlignment = Alignment.Center
            ) {
                Box(
                    modifier = Modifier
                        .shadow(
                            elevation = 12.dp,
                            shape = RoundedCornerShape(32.dp),
                            ambientColor = Color(0xFF00E5FF).copy(alpha = 0.15f),
                            spotColor = Color.Black.copy(alpha = 0.35f)
                        )
                        .clip(RoundedCornerShape(32.dp))
                        .background(
                            Brush.verticalGradient(
                                listOf(
                                    Color(0xFF1E293B),
                                    Color(0xFF0F172A)
                                )
                            )
                        )
                        .border(
                            1.dp,
                            Brush.linearGradient(
                                listOf(
                                    Color.White.copy(alpha = 0.25f),
                                    Color.Transparent,
                                    Color.Black.copy(alpha = 0.4f)
                                )
                            ),
                            RoundedCornerShape(32.dp)
                        )
                        .padding(horizontal = 10.dp, vertical = 8.dp)
                ) {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        // Tab 0: Home / Trang chủ
                        Minimalist3DNavItem(
                            selected = uiState.selectedTab == 0,
                            icon = if (uiState.selectedTab == 0) Icons.Default.Home else Icons.Outlined.Home,
                            label = "Tổng quan",
                            testTag = "nav_tab_home",
                            onClick = { onTabSelected(0) }
                        )

                        // Tab 1: Location / Vị trí
                        Minimalist3DNavItem(
                            selected = uiState.selectedTab == 1,
                            icon = if (uiState.selectedTab == 1) Icons.Default.LocationOn else Icons.Outlined.LocationOn,
                            label = "Vị trí 3D",
                            testTag = "nav_tab_location",
                            onClick = { onTabSelected(1) }
                        )
                    }
                }
            }
        }
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
        ) {
            when (uiState.selectedTab) {
                0 -> HomeScreen(
                    uiState = uiState,
                    telemetry = telemetry,
                    onToggleLocationSharing = onToggleLocationSharing,
                    onSyncNow = onSyncNow,
                    onNavigateLocation = { onTabSelected(1) },
                    onUpdateStudentProfile = onUpdateStudentProfile
                )
                1 -> LocationScreen(
                    telemetry = telemetry,
                    onToggleLocationSharing = onToggleLocationSharing,
                    onForceLocationRefresh = onSyncNow
                )
                else -> {
                    // Default fallback to Home
                    HomeScreen(
                        uiState = uiState,
                        telemetry = telemetry,
                        onToggleLocationSharing = onToggleLocationSharing,
                        onSyncNow = onSyncNow,
                        onNavigateLocation = { onTabSelected(1) },
                        onUpdateStudentProfile = onUpdateStudentProfile
                    )
                }
            }
        }
    }
}

@Composable
private fun Minimalist3DNavItem(
    selected: Boolean,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    label: String,
    testTag: String,
    onClick: () -> Unit
) {
    val activeBrush = Brush.verticalGradient(
        listOf(
            Color(0xFF0D9488),
            Color(0xFF0F766E)
        )
    )

    Box(
        modifier = Modifier
            .testTag(testTag)
            .clip(RoundedCornerShape(24.dp))
            .then(
                if (selected) {
                    Modifier
                        .shadow(4.dp, RoundedCornerShape(24.dp))
                        .background(activeBrush)
                        .border(1.dp, Color.White.copy(alpha = 0.35f), RoundedCornerShape(24.dp))
                } else {
                    Modifier
                        .background(Color.Transparent)
                }
            )
            .clickable { onClick() }
            .padding(horizontal = 22.dp, vertical = 10.dp),
        contentAlignment = Alignment.Center
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Icon(
                imageVector = icon,
                contentDescription = label,
                tint = if (selected) Color.White else Color(0xFF94A3B8),
                modifier = Modifier.size(20.dp)
            )
            Text(
                text = label,
                style = MaterialTheme.typography.labelMedium.copy(
                    fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium
                ),
                color = if (selected) Color.White else Color(0xFF94A3B8)
            )
        }
    }
}
