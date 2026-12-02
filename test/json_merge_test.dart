import 'package:cooking/features/sync/json_merge.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _item(String id, {bool selected = false}) => {
  'id': id,
  'name': id,
  'selected': selected,
};

Map<String, dynamic> _snap(List<Map<String, dynamic>> items) => {
  'version': 1,
  'items': items,
};

void main() {
  test('한쪽만 바꿨으면 그쪽 내용', () {
    final base = {'a': 1, 'b': 2};
    expect(mergeJson(base, base, {'a': 1, 'b': 3}), {'a': 1, 'b': 3});
    expect(mergeJson(base, {'a': 5, 'b': 2}, base), {'a': 5, 'b': 2});
  });

  test('두 기기가 다른 재료를 체크하면 둘 다 남는다', () {
    final base = _snap([_item('salt'), _item('carrot')]);
    final mine = _snap([_item('salt', selected: true), _item('carrot')]);
    final theirs = _snap([_item('salt'), _item('carrot', selected: true)]);
    expect(
      mergeJson(base, mine, theirs),
      _snap([
        _item('salt', selected: true),
        _item('carrot', selected: true),
      ]),
    );
  });

  test('한쪽에서 추가하고 다른 쪽에서 지우면 둘 다 반영된다', () {
    final base = _snap([_item('salt'), _item('carrot')]);
    final mine = _snap([_item('salt'), _item('carrot'), _item('onion')]);
    final theirs = _snap([_item('salt')]);
    expect(
      mergeJson(base, mine, theirs),
      _snap([_item('salt'), _item('onion')]),
    );
  });

  test('같은 항목을 둘 다 바꾸면 지금 저장하는 쪽이 이긴다', () {
    final base = _snap([_item('salt')]);
    final mine = _snap([_item('salt', selected: true)]);
    final theirs = _snap([
      {'id': 'salt', 'name': '굵은소금', 'selected': false},
    ]);
    // 이름은 다른 기기, 체크는 이 기기 — 항목 안에서도 키별로 합친다.
    expect(
      mergeJson(base, mine, theirs),
      _snap([
        {'id': 'salt', 'name': '굵은소금', 'selected': true},
      ]),
    );
    final conflict = _snap([_item('salt', selected: false)..['name'] = 'B']);
    final mineName = _snap([_item('salt')..['name'] = 'A']);
    expect(
      (mergeJson(base, mineName, conflict)['items'] as List).single['name'],
      'A',
    );
  });

  test('한쪽은 지우고 다른 쪽은 고쳤으면 지금 저장하는 쪽을 따른다', () {
    final base = _snap([_item('salt')]);
    final mine = _snap([]);
    final theirs = _snap([_item('salt', selected: true)]);
    expect(mergeJson(base, mine, theirs), _snap([]));
    expect(
      mergeJson(base, theirs, mine),
      _snap([_item('salt', selected: true)]),
    );
  });

  test('글자 목록(최근 메뉴)은 추가·삭제를 합치고 이 기기 추가가 앞에 온다', () {
    final base = {
      'titles': ['김치찌개', '라면'],
    };
    final mine = {
      'titles': ['볶음밥', '김치찌개', '라면'],
    };
    final theirs = {
      'titles': ['카레', '김치찌개'],
    };
    expect(mergeJson(base, mine, theirs), {
      'titles': ['볶음밥', '김치찌개', '카레'],
    });
  });

  test('서버 JSON의 키 순서가 달라도 같은 값으로 본다', () {
    final base = {'a': 1, 'b': 2};
    expect(mergeJson(base, {'b': 2, 'a': 1}, {'a': 1, 'b': 3}), {
      'a': 1,
      'b': 3,
    });
  });

  test('마이페이지처럼 중첩된 맵은 키별로 합친다', () {
    final base = {
      'profile': {'nickname': '도원', 'bio': ''},
      'survey': {'spicy': 1},
    };
    final mine = {
      'profile': {'nickname': '도원', 'bio': '안녕'},
      'survey': {'spicy': 1},
    };
    final theirs = {
      'profile': {'nickname': '도원', 'bio': ''},
      'survey': {'spicy': 3},
    };
    expect(mergeJson(base, mine, theirs), {
      'profile': {'nickname': '도원', 'bio': '안녕'},
      'survey': {'spicy': 3},
    });
  });
}
