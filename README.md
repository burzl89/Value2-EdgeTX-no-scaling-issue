# Value2 for EdgeTX

Value2 is an EdgeTX telemetry widget that displays one selected value prominently and, when available, the matching minimum and maximum telemetry values below it.

This repository contains a refined release candidate of the Value2 widget, prepared for color radios including the RadioMaster TX16S / TX16 MK3 class of screens.

![Value2 widget variations](docs/value2-widget-variations.png)

## Highlights

- Responsive layout for small, medium, large, and fullscreen widget zones.
- Preserves the main telemetry value as the visual focus in compact zones.
- Displays min/max telemetry values using the EdgeTX `Sensor-` and `Sensor+` fields when available.
- Configurable text color.
- Configurable min/max badge background color.
- Three min/max badge background intensity levels: `Light`, `Medium`, and `Dark`.
- Fullscreen/app mode uses the same responsive layout logic as normal widget zones.

## Installation

Copy the folder:

```text
WIDGETS/Value2
```

to the `WIDGETS` directory on your EdgeTX SD card.

The expected SD card layout is:

```text
WIDGETS/
  Value2/
    main.lua
    app.lua
    lib_log.lua
    lib_sensors.lua
    lib_widget_tools.lua
```

The repository also includes precompiled `.luac` files when available.

## Widget Options

- `Source`: telemetry source to display.
- `Text Color`: color for the sensor name, main value, unit, and min/max text.
- `Suffix`: optional text appended to the displayed source name.
- `Show Min / Max`: toggles min/max display.
- `Min / Max Background Color`: base color for the min/max badge.
- `Min / Max Background`: chooses `Light`, `Medium`, or `Dark` intensity for the badge background.

## Release Candidate Notes

This is `rc1`. Please test on your target radio and EdgeTX version before relying on it in flight.

Known focus areas for testing:

- compact widget zones,
- TX16 MK3 800x480 layouts,
- telemetry-lost behavior,
- sensors that do not provide `-` and `+` min/max fields.

## Credits

Original Value2 widget by Offer Shmuely, based on the EdgeTX widget ecosystem.

License: GPLv2.
