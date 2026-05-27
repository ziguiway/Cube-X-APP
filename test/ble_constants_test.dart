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
    expect(ExpressionMoods.dflt, 'default');
  });

  test('ExpressionAnims has all animations', () {
    expect(ExpressionAnims.blink, 'blink');
    expect(ExpressionAnims.confused, 'confused');
    expect(ExpressionAnims.laugh, 'laugh');
  });

  test('EyePositions has all positions', () {
    expect(EyePositions.left, 'e');
    expect(EyePositions.right, 'w');
    expect(EyePositions.dflt, 'default');
  });
}
