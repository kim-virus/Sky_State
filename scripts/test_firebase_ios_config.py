"""Local tests with fictitious client configuration; never contacts Firebase."""
import plistlib
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from configure_firebase_ios_local import BUNDLE_ID, import_settings, read_settings


class ImportTests(unittest.TestCase):
    def setUp(self):
        self.temp = TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.source = self.root / 'test-client.plist'
        self.client = {
            'API_KEY': 'test-ios-client', 'GOOGLE_APP_ID': '1:123:ios:test',
            'BUNDLE_ID': BUNDLE_ID, 'PROJECT_ID': 'test-project', 'GCM_SENDER_ID': '123',
        }
        self.android = 'FIREBASE_PROJECT_ID=test-project\nFIREBASE_MESSAGING_SENDER_ID=123\nAPI_BASE_URL=https://example.invalid/air\nFIREBASE_API_KEY=test-android-client\n'
        (self.root / '.env.local').write_text(self.android, encoding='utf-8')

    def save_client(self):
        self.source.write_bytes(plistlib.dumps(self.client))

    def test_separate_settings_preserve_android(self):
        self.save_client()
        import_settings(self.source, self.root)
        result = read_settings(self.root / '.env.ios.local')
        self.assertEqual(result['FIREBASE_IOS_APP_ID'], '1:123:ios:test')
        self.assertEqual(result['API_BASE_URL'], 'https://example.invalid/air')
        self.assertNotIn('FIREBASE_API_KEY', result)
        self.assertEqual((self.root / '.env.local').read_text(), self.android)

    def test_wrong_bundle_or_project_does_not_create_configuration(self):
        for field, value in [('BUNDLE_ID', 'test.other'), ('PROJECT_ID', 'other-project'),
                             ('GOOGLE_APP_ID', '1:123:android:test')]:
            with self.subTest(field=field):
                original = self.client[field]
                self.client[field] = value
                self.save_client()
                with self.assertRaises(ValueError):
                    import_settings(self.source, self.root)
                self.assertFalse((self.root / '.env.ios.local').exists())
                self.client[field] = original

    def test_invalid_reimport_preserves_existing_configuration(self):
        self.save_client()
        import_settings(self.source, self.root)
        target = self.root / '.env.ios.local'
        before = target.read_bytes()
        self.client['API_KEY'] = 'test\nUNEXPECTED=value'
        self.save_client()
        with self.assertRaises(ValueError):
            import_settings(self.source, self.root)
        self.assertEqual(target.read_bytes(), before)


if __name__ == '__main__':
    unittest.main()
