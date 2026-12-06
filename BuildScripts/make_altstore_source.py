#!/usr/bin/env python3
"""Writes the AltStore source JSON for a Moonlight Desk release."""
import argparse
import datetime
import json
import os

BUNDLE_ID = "dev.moonlightdesk.app"
ICON_PATH = "Limelight/Images.xcassets/AppIcon.appiconset/1024x%20icon.png"


def build_source(owner, version, ipa_size, now):
    repo = f"https://github.com/{owner}/moonlight-desk"
    return {
        "name": "Moonlight Desk",
        "identifier": "dev.moonlightdesk.source",
        "apps": [
            {
                "name": "Moonlight Desk",
                "bundleIdentifier": BUNDLE_ID,
                "developerName": owner,
                "localizedDescription": "Moonlight for iPhone with a glass developer keyboard, "
                "pinch zoom in trackpad mode and one-tap connection to a PC.",
                "iconURL": f"https://raw.githubusercontent.com/{owner}/moonlight-desk/desk/{ICON_PATH}",
                "versions": [
                    {
                        "version": version,
                        "date": now.strftime("%Y-%m-%dT%H:%M:%SZ"),
                        "downloadURL": f"{repo}/releases/download/desk-v{version}/MoonlightDesk.ipa",
                        "size": ipa_size,
                        "minOSVersion": "26.0",
                    }
                ],
            }
        ],
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--owner", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--ipa", required=True)
    parser.add_argument("--out", required=True)
    args = parser.parse_args()

    source = build_source(
        args.owner,
        args.version,
        os.path.getsize(args.ipa),
        datetime.datetime.now(datetime.timezone.utc),
    )
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump(source, f, indent=2)
        f.write("\n")


if __name__ == "__main__":
    main()
