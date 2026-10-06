#!/usr/bin/env python3

import os
import shutil

SOURCE = "/home/kenshin/Projects/fft-tangnano20k"
DEST = "/home/kenshin/Gowin/fft/src"

FOLDERS = [
    "rtl"
]


def copy_files_flat(src_folder, dest):
    for root, _, files in os.walk(src_folder):
        for file in files:
            src_file = os.path.join(root, file)
            dest_file = os.path.join(dest, file)

            shutil.copy2(src_file, dest_file)
            print(f"Copied: {src_file} -> {dest_file}")


def main():
    os.makedirs(DEST, exist_ok=True)

    for folder in FOLDERS:
        folder_path = os.path.join(SOURCE, folder)

        if os.path.exists(folder_path):
            print(f"\nCopying files from {folder}...")
            copy_files_flat(folder_path, DEST)
        else:
            print(folder_path)
            print(f"Missing folder: {folder}")

    print("\nDone. All files flattened into destination src.")


if __name__ == "__main__":
    main()
