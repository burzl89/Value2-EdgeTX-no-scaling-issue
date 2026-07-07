# Value2 rc1

Release candidate 1 for the EdgeTX Value2 telemetry widget.

## Changes

- Added responsive layout handling for compact through fullscreen widget zones.
- Fixed min/max placement to respect the widget zone origin.
- Prevented the main value from being scaled without reserving space for min/max.
- Added configurable min/max badge background color.
- Added three min/max badge background intensity levels: `Light`, `Medium`, and `Dark`.
- Kept the min/max badge visible while improving the main value emphasis in compact zones.
- Added a real-world style preview image for documentation.

## Installation

Copy `WIDGETS/Value2` to the `WIDGETS` folder on the EdgeTX SD card.

## Testing Requested

- TX16 MK3 800x480 screens.
- Small and top-bar-style widget zones.
- Telemetry sensors with and without min/max fields.
- Text/background color combinations on busy model-screen backgrounds.
