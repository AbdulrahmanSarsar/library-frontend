"""Regression checks for precise signature removal."""
import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

from strip_aab_signature import strip_signature


class SignatureRemovalTest(unittest.TestCase):
    def test_preserves_bundle_and_nested_meta_inf(self):
        with tempfile.TemporaryDirectory() as td:
            source = Path(td) / "signed.aab"
            output = Path(td) / "unsigned.aab"
            payload = {
                "base/manifest/AndroidManifest.xml": b"manifest",
                "BundleConfig.pb": b"config",
                "base/assets/flutter_assets/something": b"asset",
                "base/root/META-INF/SIGNATURE.SF": b"nested resource",
                "META-INF/library-info.txt": b"top level non-signing resource",
            }
            signatures = {
                "META-INF/MANIFEST.MF": b"signing manifest",
                "META-INF/DISPOSABLE.SF": b"signature",
                "META-INF/DISPOSABLE.RSA": b"certificate",
            }
            with ZipFile(source, "w") as z:
                for key, value in (payload | signatures).items():
                    z.writestr(key, value)
            self.assertEqual(set(strip_signature(source, output)), set(signatures))
            with ZipFile(output) as z:
                self.assertEqual(set(z.namelist()), set(payload))
                for key, value in payload.items():
                    self.assertEqual(z.read(key), value)

    def test_no_signature_is_rejected(self):
        with tempfile.TemporaryDirectory() as td:
            source = Path(td) / "unsigned.aab"
            output = Path(td) / "output.aab"
            with ZipFile(source, "w") as z:
                z.writestr("BundleConfig.pb", b"config")
            with self.assertRaises(ValueError):
                strip_signature(source, output)
            self.assertFalse(output.exists())

    def test_refuses_overwriting_source(self):
        with tempfile.TemporaryDirectory() as td:
            source = Path(td) / "signed.aab"
            source.write_bytes(b"original")
            with self.assertRaises(ValueError):
                strip_signature(source, source)
            self.assertEqual(source.read_bytes(), b"original")


if __name__ == "__main__":
    unittest.main()
