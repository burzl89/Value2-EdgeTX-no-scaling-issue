--[[
#########################################################################
#                                                                       #
# Telemetry Widget script for RadioMaster TX16S                         #
# Copyright "Offer Shmuely"                                             #
#                                                                       #
# License GPLv2: http://www.gnu.org/licenses/gpl-2.0.html               #
#                                                                       #
# This program is free software; you can redistribute it and/or modify  #
# it under the terms of the GNU General Public License version 2 as     #
# published by the Free Software Foundation.                            #
#                                                                       #
# This program is distributed in the hope that it will be useful        #
# but WITHOUT ANY WARRANTY; without even the implied warranty of        #
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the         #
# GNU General Public License for more details.                          #
#                                                                       #
#########################################################################


-- Widget to show a telemetry Value in smart way
--   it fill better the widget area
--   it show the min/max values of the field
--   it detect end of flight (by telemetry) and favor the min/max of the unused current value

]]


-- Author : Offer Shmuely
-- Date: 2021-2025
local app_name = "Value2"
local app_ver = "0.16"


-- imports
local LibLogClass = assert(loadScript("/WIDGETS/" .. app_name .. "/lib_log.lua", "btd"))
local LibWidgetToolsClass = assert(loadScript("/WIDGETS/" .. app_name .. "/lib_widget_tools.lua", "btd"))
local UtilsSensorsClass = assert(loadScript("/WIDGETS/" .. app_name .. "/lib_sensors.lua", "btd"))

local m_log = LibLogClass(app_name, "/WIDGETS/" .. app_name)

-- better font names
local FS={FONT_38=XXLSIZE,FONT_16=DBLSIZE,FONT_12=MIDSIZE,FONT_8=0,FONT_6=SMLSIZE}

local lib_sensors = loadScript("/WIDGETS/" .. app_name .. "/lib_sensors.lua", "btd")(m_log,app_name)
local DEFAULT_SOURCE = lib_sensors.findSourceId( {"RQLY", "VFR", "cell","cels","RSSI","RxBt"})

--------------------------------------------------------------
local function log(...)
    m_log.info(...)
end
--------------------------------------------------------------

local function update(wgt, options)
  if (wgt == nil) then return end
    wgt.options = options
    if wgt.options.Show_MinMax == nil then
        wgt.options.Show_MinMax = 1
    end
    if wgt.options.MinMaxBg == nil then
        wgt.options.MinMaxBg = 2
    end
    if wgt.options.MinMaxBgColor == nil then
        wgt.options.MinMaxBgColor = lcd.RGB(0x8B8D8B)
    end

    wgt.fieldinfo = nil
    wgt.source_name = nil
    wgt.unit = ""
    wgt.precession = -1

    wgt.source_min_id = nil
    wgt.source_max_id = nil
    wgt.last_value = 0
    wgt.last_value_min = 0
    wgt.last_value_min_valid = false
    wgt.last_value_max = 0
    wgt.last_value_max_valid = false
    wgt.tools = LibWidgetToolsClass(m_log, app_name)
    --wgt.transitions = WidgetTransitionClass(m_log,app_name)
    wgt.utils_sensors = UtilsSensorsClass(m_log,app_name)

    wgt.fieldinfo = getFieldInfo(wgt.options.Source)
    wgt.source_name = wgt.tools.getSourceNameCleaned(wgt.options.Source)
    if (wgt.source_name == nil) then
        wgt.source_name = "N/A"
    end

    wgt.isTypeSensor = false

    if (wgt.fieldinfo == nil) then
        log("getFieldInfo(%s)==nil", wgt.options.Source)
    else
        wgt.unit = wgt.tools.unitIdToString(wgt.fieldinfo.unit)

        local base_source_name = wgt.source_name
        -- log("getFieldInfo    base_source_id: %s", wgt.options.Source)
        -- log("getFieldInfo    base_source_name: %s", base_source_name)
        -- log("getFieldInfo    #base_source_name: %d", #base_source_name)
        local last_char = string.sub(base_source_name, #base_source_name,#base_source_name)
        -- log("getFieldInfo    last_char: %s", last_char)
        if last_char=="-" or last_char=="+" then
            base_source_name = string.sub(base_source_name, 1, #base_source_name - 1)
            -- log("getFieldInfo  fixed  base_source_name: %s", base_source_name)
        end

        wgt.precession = wgt.tools.getSensorPrecession(base_source_name)

        -- update min id
        local source_min_obj = getFieldInfo(base_source_name .. "-")
        if source_min_obj ~= nil then
            wgt.source_min_id = source_min_obj.id
            -- log("source_min_id: %d", wgt.source_min_id)
        end

        -- update max id
        local source_max_obj = getFieldInfo(base_source_name .. "+")
        if source_max_obj ~= nil then
            wgt.source_max_id = source_max_obj.id
            -- log("source_max_id: %d", wgt.source_max_id)
        end
        -- log("source_min_id: %d, source_max_id: %d", wgt.source_min_id, wgt.source_max_id)
    end


    wgt.isTypeSensor = wgt.tools.isSensorExist(wgt.source_name)

end

local function create(zone, options)
    local wgt = {
        zone = zone,
        options = options,
    }
    update(wgt, options)
    return wgt
end

local function prettyPrintNone(val, precession)
    -- log("prettyPrintNone - val:%s", val)
    -- log("prettyPrintNone - precession:%s", precession)
    if val == nil then
        return "N/A (nil)"
    end
    if type(val) == "table" then
        return "N/A (table)"
    end

    if precession == 0 then
        return string.format("%2.0f", val)
    elseif precession == 1 then
        return string.format("%2.1f", val)
    elseif precession == 2 then
        return string.format("%2.2f", val)
    elseif precession == 3 then
        return string.format("%2.3f", val)
    --elseif precession == -1 then
    --    return string.format("%2.5f", val)
    end

    --return string.format("%2.3f ?prec?", val)
    return string.format("%2.0f", val)
end

local FONT_LARGE_TO_SMALL = { FS.FONT_38, FS.FONT_16, FS.FONT_12, FS.FONT_8, FS.FONT_6 }

local function getFontSizeThatFits(wgt, txt, max_w, max_h, fonts)
    max_w = math.max(1, max_w or 1)
    max_h = math.max(1, max_h or 1)

    for i = 1, #fonts do
        local font_size = fonts[i]
        local w, h, v_offset = wgt.tools.lcdSizeTextFixed(txt, font_size)
        if w <= max_w and h <= max_h then
            return font_size, w, h, v_offset, true
        end
    end

    local font_size = fonts[#fonts]
    local w, h, v_offset = wgt.tools.lcdSizeTextFixed(txt, font_size)
    return font_size, w, h, v_offset, false
end

local function getFontSizeHeader(wgt, txt, max_w, max_h)
    local fonts
    if max_h > 115 then
        fonts = { FS.FONT_16, FS.FONT_12, FS.FONT_8, FS.FONT_6 }
    elseif max_h > 80 then
        fonts = { FS.FONT_12, FS.FONT_8, FS.FONT_6 }
    elseif max_h > 50 then
        fonts = { FS.FONT_8, FS.FONT_6 }
    else
        fonts = { FS.FONT_6 }
    end

    return getFontSizeThatFits(wgt, txt, max_w, max_h, fonts)
end

local function getFontSizeMinMax(wgt, txt, max_w, max_h)
    return getFontSizeThatFits(wgt, txt, max_w, max_h, { FS.FONT_8, FS.FONT_6 })
end

-- local function getFontSizePrint(wgt, txt, max_w, max_h)
--     local fs, w, h, v_correction = wgt.tools.getFontSize(wgt, txt, max_w, max_h)
--     log("getFontSize: [%s] - fs: %d, w: %d, h: %d", txt, fs, w, h)
--     return fs, w, h, v_correction
-- end

local function calcWidgetValues(wgt)
    if (wgt.isTypeSensor and wgt.last_value ~= nil and wgt.tools.isTelemetryAvailable() == false) then
    -- if (wgt.last_value ~= nil and wgt.tools.isTelemetryAvailable() == false) then
            -- log("overriding value with last_value: %s", wgt.last_value)
        return
    end

    wgt.last_value = getValue(wgt.options.Source)

    -- try to get min/max value (if exist)
    if wgt.source_min_id ~= nil and wgt.source_max_id ~= nil then
        wgt.last_value_min = getValue(wgt.source_min_id)
        wgt.last_value_min_valid = true
        wgt.last_value_max = getValue(wgt.source_max_id)
        wgt.last_value_max_valid = true
    end
end

local function mixColor(color, target_r, target_g, target_b, amount)
    local r = math.floor(color / 2048) % 32
    local g = math.floor(color / 32) % 64
    local b = color % 32

    r = math.floor(r * 255 / 31)
    g = math.floor(g * 255 / 63)
    b = math.floor(b * 255 / 31)

    r = math.floor((r * (100 - amount) + target_r * amount) / 100)
    g = math.floor((g * (100 - amount) + target_g * amount) / 100)
    b = math.floor((b * (100 - amount) + target_b * amount) / 100)

    return lcd.RGB(r, g, b)
end

local function getMinMaxBackgroundColor(wgt, has_telem, fallback_color)
    if not has_telem and wgt.isTypeSensor then
        return fallback_color
    end

    local color = wgt.options.MinMaxBgColor or lcd.RGB(0x8B8D8B)
    if wgt.options.MinMaxBg == 1 then
        return mixColor(color, 0xFF, 0xFF, 0xFF, 35)
    elseif wgt.options.MinMaxBg == 3 then
        return mixColor(color, 0, 0, 0, 35)
    end

    return color
end

local function background(wgt)
    if (wgt == nil) then return end

    calcWidgetValues(wgt)
end

------------------------------------------------------------
-- app mode (full screen)
local refresh_widget

local function refresh_app_mode(wgt, event, touchState)
    if (touchState and touchState.tapCount == 2) or (event and event == EVT_VIRTUAL_EXIT) then
        lcd.exitFullScreen()
    end

    local old_zone = wgt.zone
    wgt.zone = { x=0, y=0, w=LCD_W, h=LCD_H }
    refresh_widget(wgt, wgt.tools.isTelemetryAvailable())
    wgt.zone = old_zone
end

function refresh_widget(wgt, has_telem)
    local margin_x = 5
    local margin_y = 1
    local gap = 3
    local zone_w = wgt.zone.w
    local zone_h = wgt.zone.h
    local is_compact = zone_h < 125
    local usable_w = math.max(1, zone_w - 2 * margin_x)
    local value_color = (has_telem or not wgt.isTypeSensor) and wgt.options.TextColor or lcd.RGB(0xA4A5A4)
    local badge_color = getMinMaxBackgroundColor(wgt, has_telem, value_color)

    local header_txt = wgt.source_name .. " " .. wgt.options.Suffix
    local header_h_max = is_compact and math.min(zone_h, 24) or zone_h
    local header_font, header_w, header_h, header_v_offset = getFontSizeHeader(wgt, header_txt, usable_w, header_h_max)
    local show_header = zone_h >= 28 and header_w <= usable_w
    local top_y = margin_y
    if show_header then
        lcd.drawText(wgt.zone.x + margin_x, wgt.zone.y + top_y + header_v_offset, header_txt, header_font + wgt.options.TextColor)
        top_y = top_y + header_h + gap
    end

    local str_minmax = nil
    local mm_font, mm_w, mm_h, mm_v_offset, mm_fits = nil, 0, 0, 0, false
    local badge_h = 0
    local has_minmax = wgt.options.Show_MinMax == 1 and wgt.last_value_min_valid and wgt.last_value_max_valid
    if has_minmax and zone_h >= 45 then
        if has_telem then
            str_minmax = string.format("%s..%s", prettyPrintNone(wgt.last_value_min, wgt.precession), prettyPrintNone(wgt.last_value_max, wgt.precession))
        else
            str_minmax = string.format("%s..%s %s", prettyPrintNone(wgt.last_value_min, wgt.precession), prettyPrintNone(wgt.last_value_max, wgt.precession), wgt.unit)
        end
        mm_font, mm_w, mm_h, mm_v_offset, mm_fits = getFontSizeMinMax(wgt, str_minmax, usable_w, math.max(1, zone_h - top_y - gap))
        badge_h = mm_h + 4
        if not mm_fits or badge_h + top_y + gap > zone_h then
            str_minmax = nil
            badge_h = 0
        end
    end

    local bottom_reserve = str_minmax and (badge_h + gap) or 0
    local value_h_max = math.max(1, zone_h - top_y - bottom_reserve - margin_y)
    local str_v = prettyPrintNone(wgt.last_value, wgt.precession)
    local unit_txt = wgt.unit or ""
    local font_size_v, ts_v_w, ts_v_h, ts_v_v_offset = getFontSizeThatFits(wgt, str_v, usable_w, value_h_max, FONT_LARGE_TO_SMALL)
    local font_size_u = wgt.tools.getFontSizeRelative(font_size_v, -2)
    local ts_u_w, ts_u_h, ts_u_v_offset = wgt.tools.lcdSizeTextFixed(unit_txt, font_size_u)

    local value_total_w = ts_v_w + ts_u_w
    if value_total_w > usable_w then
        str_v = str_v .. unit_txt
        unit_txt = ""
        font_size_v, ts_v_w, ts_v_h, ts_v_v_offset = getFontSizeThatFits(wgt, str_v, usable_w, value_h_max, FONT_LARGE_TO_SMALL)
        font_size_u = font_size_v
        ts_u_w, ts_u_h, ts_u_v_offset = 0, 0, 0
        value_total_w = ts_v_w
    end

    local value_x = wgt.zone.x + (zone_w - value_total_w) / 2
    local value_y = wgt.zone.y + top_y + math.max(0, (value_h_max - ts_v_h) / 2)
    lcd.drawText(value_x, value_y + ts_v_v_offset, str_v, font_size_v + value_color)
    if ts_u_w > 0 then
        lcd.drawText(value_x + ts_v_w, value_y + (ts_v_h - ts_u_h) + ts_u_v_offset, unit_txt, font_size_u + value_color)
    end

    if str_minmax then
        local mm_x = wgt.zone.x + (zone_w - mm_w) / 2
        local mm_y = wgt.zone.y + zone_h - badge_h - margin_y
        wgt.tools.drawBadgedText(str_minmax, mm_x, mm_y, mm_font, wgt.options.TextColor, badge_color)
    end
end

local function refresh(wgt, event, touchState)
    if (wgt == nil) then return end
    if (wgt.options == nil) then return end

    calcWidgetValues(wgt)

    if (event ~= nil) then
        refresh_app_mode(wgt, event, touchState)
    else
        refresh_widget(wgt, wgt.tools.isTelemetryAvailable())
    end

    -- widget load (debugging)
    -- lcd.drawText(wgt.zone.x + wgt.zone.w, wgt.zone.y, string.format("load: %d%%", getUsage()), FS.FONT_6 + GREY + RIGHT) -- ???
    -- lcd.drawText(wgt.zone.x + wgt.zone.w, wgt.zone.y+20, string.format("isTypeSensor: %s", wgt.isTypeSensor), FS.FONT_6 + GREY + RIGHT) -- ???
end

return { name=app_name, create=create, update=update, background=background, refresh=refresh}
