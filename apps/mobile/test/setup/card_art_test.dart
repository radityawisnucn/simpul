import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/setup/presentation/card_art.dart';

void main() {
  const art = [
    'bca-kk-amex',
    'bca-paspor-gpn-blue',
    'mandiri-kk-buddha-tzu-chi',
    'mandiri-kk-livin-everyday',
    'mega-kk-first',
  ];

  test('an unpicked card is the everyday one of its bank', () {
    expect(designFor('bca', null, art), 'bca-paspor-gpn-blue');
    // No debit art, and the first credit card is a charity's.
    expect(designFor('mandiri', null, art), 'mandiri-kk-livin-everyday');
    expect(designFor('mega', null, art), 'mega-kk-first');
    expect(designFor('gopay', null, art), isNull);
  });

  test('a picked card stays while the build has it', () {
    expect(designFor('bca', 'bca-kk-amex', art), 'bca-kk-amex');
    expect(designFor('bca', 'bca-kk-gone', art), 'bca-paspor-gpn-blue');
    expect(designFor('bca', plainDesign, art), isNull);
    expect(designFor('mandiri', null, const []), isNull);
  });
}
