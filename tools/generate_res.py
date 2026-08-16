import os
from PIL import Image

RES_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'android', 'app', 'src', 'main', 'res')
ASSETS_ICON_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'assets', 'icon')

def create_xml_files():
    # 1. values/styles.xml
    values_dir = os.path.join(RES_DIR, 'values')
    os.makedirs(values_dir, exist_ok=True)
    
    styles_content = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="Theme.AppCompat.Light.NoActionBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <style name="NormalTheme" parent="Theme.AppCompat.Light.NoActionBar">
        <item name="android:windowBackground">?android:attr/colorBackground</item>
    </style>
</resources>
"""
    with open(os.path.join(values_dir, 'styles.xml'), 'w', encoding='utf-8') as f:
        f.write(styles_content)
        
    # 2. values/colors.xml
    colors_content = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0B3D2E</color>
</resources>
"""
    with open(os.path.join(values_dir, 'colors.xml'), 'w', encoding='utf-8') as f:
        f.write(colors_content)
        
    # 3. drawable/launch_background.xml
    drawable_dir = os.path.join(RES_DIR, 'drawable')
    os.makedirs(drawable_dir, exist_ok=True)
    
    launch_bg_content = """<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/ic_launcher_background" />
    <item>
        <bitmap
            android:gravity="center"
            android:src="@mipmap/ic_launcher" />
    </item>
</layer-list>
"""
    with open(os.path.join(drawable_dir, 'launch_background.xml'), 'w', encoding='utf-8') as f:
        f.write(launch_bg_content)
        
    # 4. mipmap-anydpi-v26/ic_launcher.xml
    anydpi_dir = os.path.join(RES_DIR, 'mipmap-anydpi-v26')
    os.makedirs(anydpi_dir, exist_ok=True)
    
    ic_launcher_xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
    with open(os.path.join(anydpi_dir, 'ic_launcher.xml'), 'w', encoding='utf-8') as f:
        f.write(ic_launcher_xml)

def generate_icons():
    icon_src = os.path.join(ASSETS_ICON_DIR, 'icon.png')
    fg_src = os.path.join(ASSETS_ICON_DIR, 'icon_fg.png')
    
    if not os.path.exists(icon_src):
        print("Source icon not found!")
        return

    full_img = Image.open(icon_src)
    fg_img = Image.open(fg_src)

    sizes = {
        'mipmap-mdpi': (48, 108),
        'mipmap-hdpi': (72, 162),
        'mipmap-xhdpi': (96, 216),
        'mipmap-xxhdpi': (144, 324),
        'mipmap-xxxhdpi': (192, 432),
    }

    for folder, (ic_size, fg_size) in sizes.items():
        folder_path = os.path.join(RES_DIR, folder)
        os.makedirs(folder_path, exist_ok=True)

        # Legacy icon
        resized_full = full_img.resize((ic_size, ic_size), Image.Resampling.LANCZOS)
        resized_full.save(os.path.join(folder_path, 'ic_launcher.png'))

        # Foreground adaptive icon
        resized_fg = fg_img.resize((fg_size, fg_size), Image.Resampling.LANCZOS)
        resized_fg.save(os.path.join(folder_path, 'ic_launcher_foreground.png'))
        
        print(f"Generated icons for {folder}")

def main():
    create_xml_files()
    generate_icons()
    print("Android resource generation completed successfully!")

if __name__ == '__main__':
    main()
