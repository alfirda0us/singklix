import 'package:flutter/material.dart';
import '../state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Platform Settings',
                style: TextStyle(
                  color: Color(0xFF171923),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Customize playback, downloads, and notification preferences',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
              ),
              const SizedBox(height: 22),

              // Playback card
              _SettingsCard(
                title: 'Playback & Streaming',
                children: [
                  _DropdownRow(
                    icon: Icons.high_quality_outlined,
                    title: 'Streaming Video Quality',
                    subtitle: 'Higher quality uses more bandwidth',
                    value: appState.streamingQuality,
                    options: const ['4K Ultra HD', '1080p Full HD', '720p HD', 'Auto'],
                    onChanged: (v) {
                      if (v != null) appState.updateStreamingQuality(v);
                    },
                  ),
                  const Divider(height: 24, color: Color(0xFFF0F2F5)),
                  _DropdownRow(
                    icon: Icons.subtitles_outlined,
                    title: 'Default Subtitle Language',
                    subtitle: 'Preferred subtitle track when available',
                    value: appState.subtitleLanguage,
                    options: const ['English', 'Indonesian', 'Japanese', 'Off'],
                    onChanged: (v) {
                      if (v != null) appState.updateSubtitleLanguage(v);
                    },
                  ),
                  const Divider(height: 24, color: Color(0xFFF0F2F5)),
                  _SwitchRow(
                    icon: Icons.skip_next_rounded,
                    title: 'Auto-Play Next Episode',
                    subtitle: 'Automatically start the next episode in series',
                    value: appState.autoPlayNext,
                    onChanged: appState.setAutoPlayNext,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Downloads & Notifications card
              _SettingsCard(
                title: 'Downloads & Notifications',
                children: [
                  _SwitchRow(
                    icon: Icons.download_done_rounded,
                    title: 'Smart Downloads',
                    subtitle: 'Automatically replace watched episodes with the next one',
                    value: appState.smartDownloads,
                    onChanged: appState.setSmartDownloads,
                  ),
                  const Divider(height: 24, color: Color(0xFFF0F2F5)),
                  _SwitchRow(
                    icon: Icons.notifications_active_outlined,
                    title: 'Release Notifications',
                    subtitle: 'Get alerts for trending premieres and new episodes',
                    value: appState.notificationsEnabled,
                    onChanged: appState.setNotificationsEnabled,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Account & Storage card
              _SettingsCard(
                title: 'Subscription & Storage',
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEF0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.workspace_premium, color: Color(0xFFE50914)),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Singkilix Ultra Plan (4 Screens • 4K HDR)',
                              style: TextStyle(
                                color: Color(0xFF171923),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Active • Renews on Jan 17, 2027',
                              style: TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                            color: Color(0xFF059669),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0xFFF0F2F5)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Offline Storage Used',
                            style: TextStyle(
                              color: Color(0xFF171923),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${(appState.downloads.length * 0.45).toStringAsFixed(2)} GB / 42.0 GB',
                            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (appState.downloads.length * 0.08).clamp(0.05, 0.9),
                          minHeight: 8,
                          backgroundColor: const Color(0xFFF0F2F5),
                          color: const Color(0xFFE50914),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF171923),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF4B5563), size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF171923),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: const Color(0xFFE50914),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _DropdownRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _DropdownRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF4B5563), size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF171923),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: Colors.white,
              style: const TextStyle(
                color: Color(0xFF171923),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              items: options
                  .map((opt) => DropdownMenuItem(value: opt, child: Text(opt)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
