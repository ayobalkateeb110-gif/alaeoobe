# -*- mode: python ; coding: utf-8 -*-

a = Analysis(
    ['main.py'],
    pathex=[],
    binaries=[],
    datas=[('frontend', 'frontend'), ('assets', 'assets'), ('tools', 'tools')],
    hiddenimports=['serial.tools.list_ports', 'usb.core', 'wmi'],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
)
pyz = PYZ(a.pure)
exe = EXE(
    pyz, a.scripts, a.binaries, a.datas, [],
    name='Ayoub_Service_Tool',
    debug=False,
    strip=False,
    upx=True,
    console=False,
    icon='assets/ak_logo.ico',
)
