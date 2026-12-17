import 'package:bizcard_cloud/biz_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toMap() does not store the id (it is the document name)', () {
    const card = BizCard(id: 'abc', name: 'Dana', job: 'Dev');
    expect(card.toMap().containsKey('id'), isFalse);
    expect(card.toMap()['name'], 'Dana');
    expect(card.withId('xyz').id, 'xyz');
  });
}
