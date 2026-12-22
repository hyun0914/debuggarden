import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/github_client.dart';
import '../../domain/plant_traits.dart';
import '../debug/sprite_gallery_screen.dart';
import '../painter/plant_scene.dart';
import '../plant_view.dart';
import '../routes.dart';

/// 유저명 입력 화면.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _input = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    final name = normalizeUsernameInput(_input.text);
    if (name.isEmpty) {
      setState(() => _error = 'GitHub 유저명을 입력해 주세요.');
      return;
    }
    if (!isValidUsername(name)) {
      setState(() => _error = '영문, 숫자, 하이픈(-)만 쓸 수 있고 39자 이하예요.');
      return;
    }
    setState(() => _error = null);
    Navigator.of(context).pushNamed(userRoute(name));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PlantView(
                  look: PlantAppearance(
                    stage: GrowthStage.adult,
                    condition: Condition.lively,
                    starAdornment: StarAdornment.flower,
                    vineCount: 2,
                  ),
                  size: 192,
                ),
                const SizedBox(height: 16),
                Text(
                  'Debuggarden',
                  style: text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your commits grow a garden. Bugs are fertilizer.',
                  style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'GitHub 유저명을 입력하면, 공개 활동으로 자라난\n'
                  '버그 먹는 식물 Chomp를 보여드려요.',
                  style: text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _input,
                  autofocus: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  decoration: InputDecoration(
                    labelText: 'GitHub 유저명',
                    hintText: '예: octocat',
                    prefixText: '@ ',
                    errorText: _error,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Chomp 보러 가기'),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '로그인이나 토큰 없이 GitHub 공개 정보만 사용해요.',
                  style: text.bodySmall?.copyWith(color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SpriteGalleryScreen(),
                      ),
                    ),
                    child: const Text('스프라이트 갤러리 (디버그)'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
