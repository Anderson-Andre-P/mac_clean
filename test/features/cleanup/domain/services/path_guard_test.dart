import 'package:flutter_app_template/features/cleanup/domain/services/path_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const guard = PathGuard(
    home: '/Users/ana',
    protectedPaths: ['/Users/ana/Library/Caches/Keep'],
  );

  group('refuses', () {
    for (final path in [
      '',
      'Library/Caches/a',
      '/',
      '/System/Library/Caches/a',
      '/Library/Caches/a',
      '/private/var/folders/a',
      '/usr/local/a',
      '/Users',
      '/Users/ana',
      '/Users/ana/',
      '/Users/ana/Library',
      '/Users/ana/Library/Caches',
      '/Users/ana/Documents',
      '/Users/anabela/Library/Caches/a',
      '/Users/ana/Library/Caches/../../Documents/a',
      '/Users/ana/Library/Caches/./a',
      '/Users/ana//Library/Caches/a',
      '/Users/ana/Library/Keychains/login.keychain-db',
      '/Users/ana/library/keychains/login.keychain-db',
      '/Users/ana/.ssh/id_ed25519',
      '/Users/ana/.gnupg/a',
      '/Users/ana/Projects/app/.git',
      '/Users/ana/Projects/app/.git/objects',
      '/Users/ana/Projects/app/.GIT',
      '/Users/ana/Projects/app/pubspec.lock',
      '/Users/ana/Projects/app/package-lock.json',
      '/Users/ana/Projects/app/local.properties',
      '/Users/ana/Projects/app/key.properties',
      '/Users/ana/Projects/app/release.jks',
      '/Users/ana/Projects/app/Release.KEYSTORE',
      '/Users/ana/Library/Caches/Keep',
      '/Users/ana/Library/Caches/Keep/a',
      '/Users/ana/Library/Caches/keep/a',
    ]) {
      test('"$path"', () => expect(guard.canRemove(path), isFalse));
    }

    test('shared containers, even with nothing protected inside', () {
      const bare = PathGuard(home: '/Users/ana');
      for (final path in [
        '/Users/ana/Library/Caches',
        '/Users/ana/Library/Logs',
        '/Users/ana/Library/Application Support',
        '/Users/ana/Library/Preferences',
        '/Users/ana/Library/Containers',
        '/Users/ana/Library/Developer',
      ]) {
        expect(bare.canRemove(path), isFalse, reason: path);
      }
    });

    test('a folder that contains a protected one', () {
      const nested = PathGuard(
        home: '/Users/ana',
        protectedPaths: ['/Users/ana/Library/Caches/App/Keep'],
      );
      expect(nested.canRemove('/Users/ana/Library/Caches/App'), isFalse);
    });
  });

  group('a home it cannot trust', () {
    for (final home in [
      '',
      '/',
      '/Users',
      'Users/ana',
      '/Users/ana/',
      '/a/../b',
    ]) {
      test('"$home" refuses everything', () {
        final guard = PathGuard(home: home);
        expect(guard.canRemove('$home/Library/Caches/a'), isFalse);
        expect(guard.canRemove('/Users/ana/Library/Caches/a'), isFalse);
        expect(guard.canRemove('/System/Library/a'), isFalse);
      });
    }
  });

  group('accepts', () {
    for (final path in [
      '/Users/ana/Library/Caches/com.app',
      '/Users/ana/Library/Logs/app',
      '/Users/ana/.npm/_cacache',
      '/Users/ana/.gradle/caches',
      '/Users/ana/Library/Caches/Keeper',
    ]) {
      test('"$path"', () => expect(guard.canRemove(path), isTrue));
    }
  });

  group('isProtectedName', () {
    test('flags git, lock files and signing keys', () {
      for (final name in ['.git', 'pubspec.lock', 'a.jks', 'key.properties']) {
        expect(PathGuard.isProtectedName(name), isTrue, reason: name);
      }
    });

    test('ignores ordinary files', () {
      expect(PathGuard.isProtectedName('cache.db'), isFalse);
    });
  });
}
