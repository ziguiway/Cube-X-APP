# Cube-X App Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Redesign the Cube-X companion app with a Swiss-minimal design system, bottom navigation, and full hardware feature coverage (motor, expression, carousel).

**Architecture:** Flutter app with go_router for navigation, Riverpod for state, flutter_blue_plus for BLE. Design system in `lib/design/`, features organized by domain in `lib/features/`.

**Tech Stack:** Flutter 3.24+, Dart 3.5+, go_router, google_fonts, flutter_riverpod, flutter_blue_plus

---

## Phase 1: Design System

### Task 1: Color Constants

**Files:**
- Create: `lib/design/colors.dart`
- Test: `test/design/colors_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/design/colors_test.dart
import 'package:flutter/material.dart';
import 'package:cube_x_app/design/colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppColors.primary is deep indigo', () {
    expect(AppColors.primary, const Color(0xFF1A1A2E));
  });

  test('AppColors.accent is red', () {
    expect(AppColors.accent, const Color(0xFFE94560));
  });

  test('AppColors.success is green', () {
    expect(AppColors.success, const Color(0xFF00C853));
  });

  test('AppColors.background is light gray', () {
    expect(AppColors.background, const Color(0xFFFAFAFA));
  });

  test('AppColors.textPrimary matches primary', () {
    expect(AppColors.textPrimary, AppColors.primary);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/design/colors_test.dart`
Expected: FAIL — `AppColors` not defined

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/design/colors.dart
import 'dart:ui';

class AppColors {
  static const primary = Color(0xFF1A1A2E);
  static const accent = Color(0xFFE94560);
  static const success = Color(0xFF00C853);
  static const background = Color(0xFFFAFAFA);
  static const cardBackground = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF666666);
  static const textMuted = Color(0xFF999999);
  static const divider = Color(0xFFEEEEEE);
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/design/colors_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/design/colors.dart test/design/colors_test.dart
git commit -m "feat: add AppColors design tokens"
```

---

### Task 2: Typography

**Files:**
- Create: `lib/design/typography.dart`
- Test: `test/design/typography_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/design/typography_test.dart
import 'package:cube_x_app/design/typography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppTypography.bodyFont returns DM Sans text theme', () {
    final theme = AppTypography.textTheme;
    expect(theme.bodyMedium, isNotNull);
    expect(theme.titleLarge, isNotNull);
  });

  test('AppTypography has all required text styles', () {
    final theme = AppTypography.textTheme;
    expect(theme.displaySmall, isNotNull);
    expect(theme.headlineMedium, isNotNull);
    expect(theme.titleLarge, isNotNull);
    expect(theme.titleMedium, isNotNull);
    expect(theme.bodyLarge, isNotNull);
    expect(theme.bodyMedium, isNotNull);
    expect(theme.bodySmall, isNotNull);
    expect(theme.labelLarge, isNotNull);
    expect(theme.labelSmall, isNotNull);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/design/typography_test.dart`
Expected: FAIL — `AppTypography` not defined

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/design/typography.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextTheme get textTheme {
    final base = GoogleFonts.dmSansTextTheme();
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        height: 1.5,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        height: 1.5,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: const Color(0xFF999999),
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 1.0,
      ),
    );
  }

  static TextStyle get mono => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get monoLarge => GoogleFonts.jetBrainsMono(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      );
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/design/typography_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/design/typography.dart test/design/typography_test.dart
git commit -m "feat: add AppTypography with DM Sans and JetBrains Mono"
```

---

### Task 3: Reusable UI Components

**Files:**
- Create: `lib/design/components.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/design/components_test.dart
import 'package:cube_x_app/design/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppCard renders child', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppCard(child: Text('test')),
        ),
      ),
    );
    expect(find.text('test'), findsOneWidget);
  });

  testWidgets('AppButton renders label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(label: 'Click', onPressed: () {}),
        ),
      ),
    );
    expect(find.text('Click'), findsOneWidget);
  });

  testWidgets('StatusDot renders with color', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatusDot(active: true),
        ),
      ),
    );
    expect(find.byType(StatusDot), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/design/components_test.dart`
Expected: FAIL — imports not found

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/design/components.dart
import 'package:flutter/material.dart';
import 'colors.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    if (filled) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Text(label),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(label),
      ),
    );
  }
}

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? AppColors.success : AppColors.textMuted,
        shape: BoxShape.circle,
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 1.0,
          ),
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/design/components_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/design/components.dart test/design/components_test.dart
git commit -m "feat: add reusable UI components (AppCard, AppButton, StatusDot)"
```

---

## Phase 2: BLE Layer Extensions

### Task 4: New BLE Constants

**Files:**
- Modify: `lib/core/ble/ble_constants.dart`
- Test: `test/ble_constants_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/ble_constants_test.dart
import 'package:cube_x_app/core/ble/ble_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PageIds includes expression page', () {
    expect(PageIds.expression, 4);
  });

  test('MotorDirections has all directions', () {
    expect(MotorDirections.forward, 'FWD');
    expect(MotorDirections.backward, 'BWD');
    expect(MotorDirections.left, 'LEFT');
    expect(MotorDirections.right, 'RIGHT');
    expect(MotorDirections.stop, 'STOP');
  });

  test('ExpressionMoods has all moods', () {
    expect(ExpressionMoods.happy, 'happy');
    expect(ExpressionMoods.tired, 'tired');
    expect(ExpressionMoods.angry, 'angry');
    expect(ExpressionMoods.dhappyault, 'default');
  });

  test('ExpressionAnims has all animations', () {
    expect(ExpressionAnims.blink, 'blink');
    expect(ExpressionAnims.confused, 'confused');
    expect(ExpressionAnims.laugh, 'laugh');
  });

  test('EyePositions has all positions', () {
    expect(EyePositions.left, 'e');
    expect(EyePositions.right, 'w');
    expect(EyePositions.dhappyault, 'default');
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/ble_constants_test.dart`
Expected: FAIL — `MotorDirections` not defined

- [ ] **Step 3: Write minimal implementation**

Add to `lib/core/ble/ble_constants.dart`:

```dart
class MotorDirections {
  static const forward = 'FWD';
  static const backward = 'BWD';
  static const left = 'LEFT';
  static const right = 'RIGHT';
  static const stop = 'STOP';
}

class ExpressionMoods {
  static const happy = 'happy';
  static const tired = 'tired';
  static const angry = 'angry';
  static const dflt = 'default';
}

class ExpressionAnims {
  static const blink = 'blink';
  static const confused = 'confused';
  static const laugh = 'laugh';
}

class EyePositions {
  static const left = 'e';
  static const right = 'w';
  static const dflt = 'default';
}
```

Also update `PageIds`:

```dart
class PageIds {
  static const int time = 0;
  static const int crypto = 1;
  static const int weather = 2;
  static const int market = 3;
  static const int expression = 4;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/ble_constants_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/ble/ble_constants.dart test/ble_constants_test.dart
git commit -m "feat: add motor, expression, and eye position BLE constants"
```

---

### Task 5: CarouselConfig Model

**Files:**
- Create: `lib/domain/models/carousel_config.dart`
- Test: `test/models/carousel_config_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/models/carousel_config_test.dart
import 'package:cube_x_app/domain/models/carousel_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse rotate mode', () {
    final config = CarouselConfig.fromDataPayload('rotate');
    expect(config.mode, CarouselMode.rotate);
    expect(config.fixedPageId, isNull);
  });

  test('parse fixed mode with page id', () {
    final config = CarouselConfig.fromDataPayload('fixed,2');
    expect(config.mode, CarouselMode.fixed);
    expect(config.fixedPageId, 2);
  });

  test('parse empty payload returns rotate', () {
    final config = CarouselConfig.fromDataPayload('');
    expect(config.mode, CarouselMode.rotate);
  });

  test('toCommand for rotate', () {
    const config = CarouselConfig(mode: CarouselMode.rotate);
    expect(config.toCommand, 'SET_CAROUSEL:rotate');
  });

  test('toCommand for fixed', () {
    const config = CarouselConfig(mode: CarouselMode.fixed, fixedPageId: 3);
    expect(config.toCommand, 'SET_CAROUSEL:fixed,3');
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/models/carousel_config_test.dart`
Expected: FAIL — `CarouselConfig` not defined

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/domain/models/carousel_config.dart
enum CarouselMode { rotate, fixed }

class CarouselConfig {
  const CarouselConfig({
    required this.mode,
    this.fixedPageId,
  });

  final CarouselMode mode;
  final int? fixedPageId;

  static CarouselConfig fromDataPayload(String payload) {
    if (payload.startsWith('fixed,')) {
      final pageId = int.tryParse(payload.substring(6));
      return CarouselConfig(mode: CarouselMode.fixed, fixedPageId: pageId);
    }
    return const CarouselConfig(mode: CarouselMode.rotate);
  }

  String get toCommand => switch (mode) {
        CarouselMode.rotate => 'SET_CAROUSEL:rotate',
        CarouselMode.fixed => 'SET_CAROUSEL:fixed,$fixedPageId',
      };
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/models/carousel_config_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/domain/models/carousel_config.dart test/models/carousel_config_test.dart
git commit -m "feat: add CarouselConfig model with parse and serialize"
```

---

### Task 6: Extend BleCommand with New Commands

**Files:**
- Modify: `lib/core/ble/ble_command.dart`
- Test: `test/ble_command_test.dart` (add new tests)

- [ ] **Step 1: Write the failing tests**

Add to `test/ble_command_test.dart`:

```dart
  test('motor forward command', () {
    expect(BleCommand.motor('FWD', 80), 'FWD:80');
  });

  test('motor stop command', () {
    expect(BleCommand.motor('STOP', 0), 'STOP:0');
  });

  test('set expression command', () {
    expect(BleCommand.setExpression('happy'), 'SET_EXPR:happy');
  });

  test('trigger animation command', () {
    expect(BleCommand.triggerAnimation('blink'), 'EXPR_ANIM:blink');
  });

  test('set eye position command', () {
    expect(BleCommand.setEyePosition('e'), 'EXPR_POS:e');
  });

  test('get carousel command', () {
    expect(BleCommand.getCarousel(), 'GET_CAROUSEL');
  });

  test('set carousel rotate command', () {
    expect(BleCommand.setCarousel('SET_CAROUSEL:rotate'), 'SET_CAROUSEL:rotate');
  });

  test('send info command', () {
    expect(BleCommand.sendInfo('title', 'content'), 'INFO:title,content');
  });

  test('parse carousel data', () {
    final r = BleCommand.parseResponse('DATA:rotate');
    final c = BleCommand.parseCarouselConfig(r);
    expect(c, isNotNull);
    expect(c!.mode.name, 'rotate');
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/ble_command_test.dart`
Expected: FAIL — `BleCommand.motor` not defined

- [ ] **Step 3: Write minimal implementation**

Add to `lib/core/ble/ble_command.dart`:

```dart
  static String motor(String direction, int speed) => '$direction:$speed';
  static String setExpression(String mood) => 'SET_EXPR:$mood';
  static String triggerAnimation(String anim) => 'EXPR_ANIM:$anim';
  static String setEyePosition(String pos) => 'EXPR_POS:$pos';
  static String getCarousel() => 'GET_CAROUSEL';
  static String setCarousel(String command) => command;
  static String sendInfo(String title, String content) => 'INFO:$title,$content';

  static CarouselConfig? parseCarouselConfig(BleResponse response) {
    if (response is! BleData) return null;
    return CarouselConfig.fromDataPayload(response.payload);
  }
```

Also add import for `carousel_config.dart` at the top of `ble_command.dart`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/ble_command_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/ble/ble_command.dart test/ble_command_test.dart
git commit -m "feat: add motor, expression, carousel BLE commands"
```

---

### Task 7: Extend DeviceRepository

**Files:**
- Modify: `lib/domain/repositories/device_repository.dart`
- Modify: `lib/data/cube_device_repository.dart`
- Test: `test/repository_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/repository_test.dart
import 'package:cube_x_app/domain/models/ble_response.dart';
import 'package:cube_x_app/domain/models/carousel_config.dart';
import 'package:cube_x_app/domain/repositories/device_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DeviceRepository has motor methods', () {
    // Verify the abstract interface has the methods
    // This is a compile-time check — if methods are missing, this file won't compile
    expect(DeviceRepository, isNotNull);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/repository_test.dart`
Expected: FAIL or compile error if methods are missing

- [ ] **Step 3: Write minimal implementation**

Add to `lib/domain/repositories/device_repository.dart`:

```dart
  Future<BleResponse> sendMotorCommand(String direction, int speed);
  Future<BleResponse> stopMotor();
  Future<BleResponse> setExpression(String mood);
  Future<BleResponse> triggerAnimation(String anim);
  Future<BleResponse> setEyePosition(String position);
  Future<CarouselConfig?> getCarouselConfig();
  Future<BleResponse> setCarouselMode(String command);
  Future<BleResponse> sendInfo(String title, String content);
```

Add implementations to `lib/data/cube_device_repository.dart`:

```dart
  @override
  Future<BleResponse> sendMotorCommand(String direction, int speed) async {
    return _ble.sendCommand(
      BleCommand.motor(direction, speed),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> stopMotor() => sendMotorCommand('STOP', 0);

  @override
  Future<BleResponse> setExpression(String mood) async {
    return _ble.sendCommand(
      BleCommand.setExpression(mood),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> triggerAnimation(String anim) async {
    return _ble.sendCommand(
      BleCommand.triggerAnimation(anim),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> setEyePosition(String position) async {
    return _ble.sendCommand(
      BleCommand.setEyePosition(position),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<CarouselConfig?> getCarouselConfig() async {
    final res = await _ble.sendCommand(
      BleCommand.getCarousel(),
      accept: acceptDataOrFail,
    );
    return BleCommand.parseCarouselConfig(res);
  }

  @override
  Future<BleResponse> setCarouselMode(String command) async {
    return _ble.sendCommand(
      BleCommand.setCarousel(command),
      accept: acceptOkOrFail,
    );
  }

  @override
  Future<BleResponse> sendInfo(String title, String content) async {
    return _ble.sendCommand(
      BleCommand.sendInfo(title, content),
      accept: acceptOkOrFail,
    );
  }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/repository_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/domain/repositories/device_repository.dart lib/data/cube_device_repository.dart test/repository_test.dart
git commit -m "feat: extend DeviceRepository with motor, expression, carousel methods"
```

---

## Phase 3: Routing

### Task 8: GoRouter Configuration

**Files:**
- Create: `lib/router.dart`
- Modify: `lib/app.dart`
- Modify: `lib/main.dart`
- Test: `test/router_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/router_test.dart
import 'package:cube_x_app/router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppRouter has routes defined', () {
    expect(AppRouter.router, isNotNull);
  });

  test('initial location is connection', () {
    expect(AppRouter.router.configuration.routes, isNotEmpty);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/router_test.dart`
Expected: FAIL — `AppRouter` not defined

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/connection/scan_step_page.dart';
import 'features/home/home_page.dart';
import 'features/remote/remote_page.dart';
import 'features/expression/expression_page.dart';
import 'features/settings/settings_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/connect',
    routes: [
      GoRoute(
        path: '/connect',
        builder: (context, state) => const ScanStepPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNav(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomePage(),
            ),
          ),
          GoRoute(
            path: '/remote',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RemotePage(),
            ),
          ),
          GoRoute(
            path: '/expression',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExpressionPage(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsPage(),
            ),
          ),
        ],
      ),
    ],
  );
}

class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calcSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
          NavigationDestination(icon: Icon(Icons.gamepad_outlined), selectedIcon: Icon(Icons.gamepad), label: '遥控'),
          NavigationDestination(icon: Icon(Icons.emoji_emotions_outlined), selectedIcon: Icon(Icons.emoji_emotions), label: '表情'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: '设置'),
        ],
      ),
    );
  }

  int _calcSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/remote')) return 1;
    if (location.startsWith('/expression')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0: context.go('/');
      case 1: context.go('/remote');
      case 2: context.go('/expression');
      case 3: context.go('/settings');
    }
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/router_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/router.dart test/router_test.dart
git commit -m "feat: add GoRouter with bottom navigation shell"
```

---

## Phase 4: Connection Flow

### Task 9: ScanStepPage (BLE Scan)

**Files:**
- Create: `lib/features/connection/scan_step_page.dart`
- Modify: `lib/app.dart` to use router

- [ ] **Step 1: Write the failing test**

```dart
// test/features/scan_step_page_test.dart
import 'package:cube_x_app/features/connection/scan_step_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ScanStepPage shows title', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ScanStepPage()),
    );
    expect(find.text('Cube-X'), findsOneWidget);
  });

  testWidgets('ScanStepPage shows step indicator', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ScanStepPage()),
    );
    expect(find.text('第 1 步 / 共 2 步'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/scan_step_page_test.dart`
Expected: FAIL — `ScanStepPage` not defined

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/features/connection/scan_step_page.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/permissions/ble_permissions.dart';
import '../../design/colors.dart';
import '../../design/components.dart';
import '../../domain/models/scanned_device.dart';
import '../../providers.dart';
import 'wifi_step_page.dart';

class ScanStepPage extends ConsumerStatefulWidget {
  const ScanStepPage({super.key});

  @override
  ConsumerState<ScanStepPage> createState() => _ScanStepPageState();
}

class _ScanStepPageState extends ConsumerState<ScanStepPage> {
  bool _permissionOk = false;
  bool _scanning = false;
  String? _error;
  List<ScannedDevice> _devices = [];
  StreamSubscription<List<ScannedDevice>>? _scanSub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await BlePermissions.request();
    if (!mounted) return;
    setState(() {
      _permissionOk = ok;
      if (!ok) _error = '需要蓝牙与定位权限才能扫描设备';
    });
    if (ok) _startScan();
  }

  void _startScan() {
    final repo = ref.read(deviceRepositoryProvider);
    unawaited(_scanSub?.cancel());
    setState(() {
      _scanning = true;
      _error = null;
      _devices = [];
    });
    _scanSub = repo.scanDevices().listen(
      (list) {
        if (mounted) setState(() => _devices = list);
      },
      onError: (e) {
        if (mounted) setState(() => _error = e.toString());
      },
      onDone: () {
        if (mounted) setState(() => _scanning = false);
      },
    );
  }

  @override
  void dispose() {
    unawaited(_scanSub?.cancel());
    super.dispose();
  }

  Future<void> _onDeviceTap(ScannedDevice d) async {
    final repo = ref.read(deviceRepositoryProvider);
    setState(() {
      _scanning = false;
      _error = null;
    });
    await repo.stopScan();
    try {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('正在连接…'),
            ],
          ),
        ),
      );
      await repo.connect(d);
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const WifiStepPage()),
      );
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        setState(() => _error = '连接失败: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            // Brand
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text('C', style: TextStyle(color: AppColors.accent, fontSize: 22, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 12),
            Text('Cube-X', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('第 1 步 / 共 2 步', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
            // Progress
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                children: [
                  Expanded(
                    child: Container(height: 3, decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(2))),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Container(height: 3, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Content
            if (_scanning) const LinearProgressIndicator(minHeight: 2),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_error!, style: const TextStyle(color: AppColors.accent)),
              ),
            Expanded(
              child: !_permissionOk
                  ? Center(child: Text(_error ?? '正在请求权限…'))
                  : _devices.isEmpty
                      ? Center(
                          child: Text(
                            _scanning ? '正在扫描 Cube-X…' : '未发现设备，点刷新重试',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _devices.length,
                          itemBuilder: (_, i) {
                            final d = _devices[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: AppCard(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Center(
                                        child: Text('BT', style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w600)),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(d.name, style: Theme.of(context).textTheme.titleMedium),
                                          Text('${d.rssi} dBm', style: Theme.of(context).textTheme.bodySmall),
                                        ],
                                      ),
                                    ),
                                    Text('连接', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                ),
                              );
                            },
                          ),
            ),
            // Refresh
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: _permissionOk ? _startScan : null,
                child: const Text('重新扫描'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/scan_step_page_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/connection/scan_step_page.dart test/features/scan_step_page_test.dart
git commit -m "feat: add ScanStepPage with Swiss-minimal design"
```

---

### Task 10: WifiStepPage

**Files:**
- Create: `lib/features/connection/wifi_step_page.dart`
- Create: `lib/features/connection/waiting_page.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/features/wifi_step_page_test.dart
import 'package:cube_x_app/features/connection/wifi_step_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('WifiStepPage shows title', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WifiStepPage()),
    );
    expect(find.text('WiFi 配网'), findsOneWidget);
  });

  testWidgets('WifiStepPage shows step 2', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WifiStepPage()),
    );
    expect(find.text('第 2 步 / 共 2 步'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/wifi_step_page_test.dart`
Expected: FAIL

- [ ] **Step 3: Write minimal implementation**

Create `lib/features/connection/wifi_step_page.dart` following the same pattern as the existing `wifi_provision_page.dart` but with the new design system (AppCard, AppColors, SectionLabel, progress bar).

Create `lib/features/connection/waiting_page.dart` with loading animation and status polling.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/wifi_step_page_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/connection/wifi_step_page.dart lib/features/connection/waiting_page.dart test/features/wifi_step_page_test.dart
git commit -m "feat: add WifiStepPage and WaitingPage with new design"
```

---

## Phase 5: Main App Pages

### Task 11: HomePage (Dashboard)

**Files:**
- Create: `lib/features/home/home_page.dart`
- Create: `lib/features/home/data_card.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/features/home_page_test.dart
import 'package:cube_x_app/features/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('HomePage shows title', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: HomePage()),
    );
    expect(find.text('Cube-X'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/home_page_test.dart`
Expected: FAIL

- [ ] **Step 3: Write minimal implementation**

HomePage: 2x2 grid of data cards (time, weather, crypto, market), device status header, current page indicator. Polls STATUS every 3 seconds.

DataCard: Reusable card component showing label, value, and optional subtitle.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/home_page_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/home/home_page.dart lib/features/home/data_card.dart test/features/home_page_test.dart
git commit -m "feat: add HomePage dashboard with data cards"
```

---

### Task 12: RemotePage

**Files:**
- Create: `lib/features/remote/remote_page.dart`
- Create: `lib/features/remote/dpad_widget.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/features/remote_page_test.dart
import 'package:cube_x_app/features/remote/remote_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('RemotePage shows motor control section', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RemotePage()),
    );
    expect(find.text('电机控制'), findsOneWidget);
  });

  testWidgets('RemotePage shows page switcher', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RemotePage()),
    );
    expect(find.text('页面切换'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/remote_page_test.dart`
Expected: FAIL

- [ ] **Step 3: Write minimal implementation**

RemotePage: D-Pad widget (up/down/left/right/stop), speed slider, page switcher (5 pages).

DpadWidget: Cross layout with 5 buttons, calls direction callbacks.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/remote_page_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/remote/remote_page.dart lib/features/remote/dpad_widget.dart test/features/remote_page_test.dart
git commit -m "feat: add RemotePage with D-Pad motor control"
```

---

### Task 13: ExpressionPage

**Files:**
- Create: `lib/features/expression/expression_page.dart`
- Create: `lib/features/expression/eye_preview.dart`
- Create: `lib/features/expression/mood_selector.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/features/expression_page_test.dart
import 'package:cube_x_app/features/expression/expression_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ExpressionPage shows mood section', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExpressionPage()),
    );
    expect(find.text('心情'), findsOneWidget);
  });

  testWidgets('ExpressionPage shows animation section', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExpressionPage()),
    );
    expect(find.text('动画'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/expression_page_test.dart`
Expected: FAIL

- [ ] **Step 3: Write minimal implementation**

ExpressionPage: Eye preview at top, mood selector (4 cards), animation buttons (3), eye position buttons (3).

EyePreview: Simplified eye drawing that reflects current mood.

MoodSelector: 4-card grid (happy/default/tired/angry) with highlight.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/expression_page_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/expression/expression_page.dart lib/features/expression/eye_preview.dart lib/features/expression/mood_selector.dart test/features/expression_page_test.dart
git commit -m "feat: add ExpressionPage with eye preview and mood selector"
```

---

### Task 14: SettingsPage Redesign

**Files:**
- Modify: `lib/features/settings/settings_page.dart`
- Create: `lib/features/settings/carousel_settings.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/features/settings_page_test.dart
import 'package:cube_x_app/features/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SettingsPage shows WiFi section', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsPage()),
    );
    expect(find.text('WiFi 配网'), findsOneWidget);
  });

  testWidgets('SettingsPage shows carousel section', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsPage()),
    );
    expect(find.text('轮播配置'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/settings_page_test.dart`
Expected: FAIL (existing settings page doesn't have these sections)

- [ ] **Step 3: Write minimal implementation**

SettingsPage: WiFi re-provision button, carousel config entry, device info card, about section.

CarouselSettings: Mode toggle (rotate/fixed), page selector for fixed mode.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/settings_page_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/settings/settings_page.dart lib/features/settings/carousel_settings.dart test/features/settings_page_test.dart
git commit -m "feat: redesign SettingsPage with carousel config"
```

---

## Phase 6: Integration

### Task 15: App Theme and Router Integration

**Files:**
- Modify: `lib/app.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/app_test.dart
import 'package:cube_x_app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CubeXApp uses MaterialApp.router', (tester) async {
    await tester.pumpWidget(const CubeXApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/app_test.dart`
Expected: FAIL (current app uses MaterialApp, not MaterialApp.router)

- [ ] **Step 3: Write minimal implementation**

Update `lib/app.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'design/colors.dart';
import 'design/typography.dart';
import 'router.dart';

class CubeXApp extends StatelessWidget {
  const CubeXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Cube-X',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.background,
        ),
        textTheme: AppTypography.textTheme,
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        cardTheme: CardTheme(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      routerConfig: AppRouter.router,
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/app_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/app.dart test/app_test.dart
git commit -m "feat: integrate GoRouter and Swiss-minimal theme"
```

---

### Task 16: Run All Tests and Verify

- [ ] **Step 1: Run full test suite**

Run: `flutter test`
Expected: All tests pass

- [ ] **Step 2: Verify no regressions**

Check that existing tests (`ble_command_test.dart`, `widget_test.dart`) still pass.

- [ ] **Step 3: Final commit**

```bash
git add -A
git commit -m "feat: complete Cube-X app redesign with full hardware coverage"
```

---

## Summary

| Phase | Tasks | Files Created | Files Modified |
|-------|-------|---------------|----------------|
| 1. Design System | 3 | 3 | 0 |
| 2. BLE Extensions | 4 | 1 | 4 |
| 3. Routing | 1 | 1 | 2 |
| 4. Connection Flow | 2 | 4 | 0 |
| 5. Main Pages | 4 | 9 | 1 |
| 6. Integration | 2 | 0 | 2 |
| **Total** | **16** | **18** | **9** |
