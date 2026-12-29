local JSON = require("cjson")
local bit = require("bit")
local KEY_RUNNING_WORK_STATUS = "running_status"
local VALUE_VERSION = 66
local BYTE_DEVICE_TYPE = 0xDB
local BYTE_CONTROL_REQUEST = 0x02
local BYTE_QUERY_REQUEST = 0x03
local BYTE_PROTOCOL_HEAD = 0xAA
local BYTE_PROTOCOL_LENGTH = 0x0A
local BYTE_POWER_ON = 0x01
local BYTE_POWER_OFF = 0x00
local BYTE_CONTROL_WORK_STATUS_START = 0x01
local BYTE_CONTROL_WORK_STATUS_PAUSE = 0x00
local BYTE_RUNNING_WORK_STATUS_IDLE = 0x00
local BYTE_RUNNING_WORK_STATUS_STANDBY = 0x01
local BYTE_RUNNING_WORK_STATUS_START = 0x02
local BYTE_RUNNING_WORK_STATUS_PAUSE = 0x03
local BYTE_RUNNING_WORK_STATUS_END = 0x04
local BYTE_RUNNING_WORK_STATUS_FAULT = 0x05
local BYTE_RUNNING_WORK_STATUS_DELAY = 0x06
local BYTE_MODE_NORMAL = 0x00
local BYTE_MODE_FACTORY_TEST = 0x01
local BYTE_MODE_SERVICE = 0x02
local BYTE_MODE_NORMAL_CONTINUS = 0x03
local cloud_cycle = {}
local protocolV2Table = {}
local caMap = {}
local paramsTable = {}
local function paramsInit()
	paramsTable.power = 0
	paramsTable.controlWorkStatus = 0
	paramsTable.runningWorkStatus = 0
	paramsTable.mode = 0
	paramsTable.program = 0
	paramsTable.waterLevel = 0
	paramsTable.dryer = 0
	paramsTable.soakCount = 0
	paramsTable.temperature = 0
	paramsTable.washTime = 0
	paramsTable.dehydrationMin = 0
	paramsTable.dehydrationSpeed = 0
	paramsTable.detergent = 0
	paramsTable.softener = 0
	paramsTable.byte13 = 0
	paramsTable.progress = 0
	paramsTable.memory = 0
	paramsTable.appointment = 0
	paramsTable.spray_wash = 0
	paramsTable.old_speedy = 0
	paramsTable.nightly = 0
	paramsTable.lock = 0
	paramsTable.down_light = 0
	paramsTable.easy_ironing = 0
	paramsTable.beforehand_wash = 0
	paramsTable.super_clean_wash = 0
	paramsTable.intelligent_wash = 0
	paramsTable.strong_wash = 0
	paramsTable.steam_wash = 0
	paramsTable.fast_clean_wash = 0
	paramsTable.soak = 0
	paramsTable.appointment_time_low_byte = 0
	paramsTable.appointment_time_high_byte = 0
	paramsTable.remainTime = 0
	paramsTable.errorCode = 0
	paramsTable.wash_time_value = 0
	paramsTable.dehydration_time_value = 0
	paramsTable.stains = 0
	paramsTable.dirty_degree = 0
	paramsTable.add_rinse = 0
	paramsTable.ultraviolet_lamp = 0
	paramsTable.eye_wash = 0
	paramsTable.microbubble = 0
	paramsTable.wind_dispel = 0
	paramsTable.water_plus = 0
	paramsTable.silent = 0
	paramsTable.speedy = 0
	paramsTable.byte29 = 0
	paramsTable.byte31 = 0
	paramsTable.byte21 = 0
	paramsTable.byte22 = 0
	paramsTable.active_oxygen = 0
	paramsTable.ai = 0
	paramsTable.disinfectant = 0
	paramsTable.deviceSubType = "0"
	paramsTable.expertStep = 0
	paramsTable.device_software_version = 0
	paramsTable.protocol_v = 1
	paramsTable.byte16 = 0
	paramsTable.water_consumption = 0
	paramsTable.power_consumption = 0
	paramsTable.clean_notification = 0
	paramsTable.fresh_air = 0
	paramsTable.byte55 = 0
	cloud_cycle = {}
	protocolV2Table = {}
	caMap = {}
end
local protocol_02ca_control = {
	["ca_voice_volume"] = { ["type"] = 0x02, ["length"] = -1 },
	["ca_voice_type"] = { ["type"] = 0x03, ["length"] = 1 },
	["ca_cycle_recommend"] = { ["type"] = 0x04, ["length"] = 1 },
	["ca_voice_not_disturb_switch"] = { ["type"] = 0x05, ["length"] = 1 },
	["ca_voice_not_disturb_start"] = { ["type"] = 0x06, ["length"] = -1 },
	["ca_voice_not_disturb_end"] = { ["type"] = 0x07, ["length"] = -1 },
	["ca_keep_fresh_follow_up_cycle"] = { ["type"] = 0x09, ["length"] = 1 },
	["ca_voice_colour"] = { ["type"] = 0x0a, ["length"] = 1 },
	["ca_auto_door_switch"] = { ["type"] = 0x0c, ["length"] = 1 },
	["ca_dirty_level"] = { ["type"] = 0xd2, ["length"] = 1 },
	["ca_care_level"] = { ["type"] = 0xd3, ["length"] = 1 },
	["ca_infrared_door"] = { ["type"] = 0xde, ["length"] = 1 },
	["ca_cycle_sort_memory"] = { ["type"] = 0xe3, ["length"] = 1 },
	["ca_cycle_sync"] = { ["type"] = 0xe4, ["length"] = -1 },
	["ca_refreshing"] = { ["type"] = 0xe5, ["length"] = 1 },
	["ca_wash_dry_link"] = { ["type"] = 0xe6, ["length"] = 1 },
	["ca_detergent_lack_threshold"] = { ["type"] = 0xe8, ["length"] = 1 },
	["ca_softener_lack_threshold"] = { ["type"] = 0xe9, ["length"] = 1 },
	["ca_smart_line"] = { ["type"] = 0xeb, ["length"] = 1 },
	["ca_tube_clean_time"] = { ["type"] = 0xea, ["length"] = 1 },
	["ca_default_anion_switch"] = { ["type"] = 0xec, ["length"] = 1 },
	["ca_location_code"] = { ["type"] = 0xee, ["length"] = -1 },
	["running_prpgress_detail"] = { ["type"] = 0xf2, ["length"] = -1 },
	["ca_detergent_lack"] = { ["type"] = 0xef, ["length"] = 1 },
	["ca_softner_lack"] = { ["type"] = 0xf1, ["length"] = 1 },
}
local tlv03dbQueryTable = {
	[1] = 0xAA,
	[2] = 0x0B,
	[3] = 0xDB,
	[4] = 0x00,
	[5] = 0x00,
	[6] = 0x00,
	[7] = 0x00,
	[8] = 0x00,
	[9] = 0x00,
	[10] = 0x03,
	[11] = 0xDB,
	[12] = 0x3C,
}
local tlv02dbControlMapping = {
	["power"] = { ["type"] = 0x01, ["length"] = 1, ["value"] = { ["on"] = 1, ["off"] = 0 } },
	["control_status"] = { ["type"] = 0x02, ["length"] = 1, ["value"] = { ["start"] = 1, ["pause"] = 0 } },
	["program"] = { ["type"] = 0x04, ["length"] = 1 },
	["water_level"] = { ["type"] = 0x05, ["length"] = 1 },
	["dryer"] = { ["type"] = 0x06, ["length"] = 1 },
	["soak_count"] = { ["type"] = 0x07, ["length"] = 1 },
	["temperature"] = { ["type"] = 0x08, ["length"] = 1 },
	["dehydration_speed"] = { ["type"] = 0x09, ["length"] = 1 },
	["wash_time"] = { ["type"] = 0x0A, ["length"] = 1 },
	["detergent"] = { ["type"] = 0x0B, ["length"] = 1 },
	["softener"] = { ["type"] = 0x0C, ["length"] = 1 },
	["appointment_time"] = { ["type"] = 0x0D, ["length"] = 2 },
	["memory"] = { ["type"] = 0x0E, ["length"] = 1 },
	["appointment"] = { ["type"] = 0x0F, ["length"] = 1 },
	["spray_wash"] = { ["type"] = 0x10, ["length"] = 1 },
	["speedy"] = { ["type"] = 0x11, ["length"] = 1 },
	["nightly"] = { ["type"] = 0x12, ["length"] = 1 },
	["lock"] = { ["type"] = 0x13, ["length"] = 1 },
	["light"] = { ["type"] = 0x14, ["length"] = 1 },
	["easy_ironing"] = { ["type"] = 0x15, ["length"] = 1 },
	["beforehand_wash"] = { ["type"] = 0x16, ["length"] = 1 },
	["super_clean_wash"] = { ["type"] = 0x17, ["length"] = 1 },
	["intelligent_wash"] = { ["type"] = 0x18, ["length"] = 1 },
	["strong_wash"] = { ["type"] = 0x19, ["length"] = 1 },
	["steam_wash"] = { ["type"] = 0x1A, ["length"] = 1 },
	["fast_clean_wash"] = { ["type"] = 0x1B, ["length"] = 1 },
	["disinfectant"] = { ["type"] = 0x1C, ["length"] = 1 },
	["stains"] = { ["type"] = 0x1D, ["length"] = 1 },
	["ultraviolet_lamp"] = { ["type"] = 0x1E, ["length"] = 1 },
	["soak"] = { ["type"] = 0x1F, ["length"] = 1 },
	["water_quality_link"] = { ["type"] = 0x22, ["length"] = 1 },
	["dehydration_time"] = { ["type"] = 0x27, ["length"] = 1 },
	["material"] = { ["type"] = 0x36, ["length"] = 1 },
	["ai"] = { ["type"] = 0x3A, ["length"] = 1 },
	["custom_cycle"] = { ["type"] = 0x3B, ["length"] = 1 },
	["cycle_sort_memory"] = { ["type"] = 0x3E, ["length"] = 1 },
	["cycle_sync"] = { ["type"] = 0x40, ["length"] = -1 },
	["detergent_density"] = { ["type"] = 0x41, ["length"] = 1 },
	["softener_density"] = { ["type"] = 0x42, ["length"] = 1 },
	["detergent_all"] = { ["type"] = 0x43, ["length"] = 1 },
	["softener_all"] = { ["type"] = 0x44, ["length"] = 1 },
	["detergent_density_all"] = { ["type"] = 0x45, ["length"] = 1 },
	["softener_density_all"] = { ["type"] = 0x46, ["length"] = 1 },
}
local tlv02ddControlMapping = { ["softCode"] = { ["type"] = 0x01, ["length"] = -1 } }
local tlv03dbReportMapping = {
	[1] = { ["name"] = "power", ["value"] = { [0] = "off", [1] = "on" } },
	[4] = { ["name"] = "program" },
	[5] = { ["name"] = "water_level" },
	[6] = { ["name"] = "dryer" },
	[7] = { ["name"] = "soak_count" },
	[8] = { ["name"] = "temperature" },
	[9] = { ["name"] = "dehydration_speed" },
	[10] = { ["name"] = "wash_time" },
	[11] = { ["name"] = "detergent" },
	[12] = { ["name"] = "softener" },
	[13] = { ["name"] = "appointment_time" },
	[14] = { ["name"] = "memory" },
	[15] = { ["name"] = "appointment" },
	[16] = { ["name"] = "spray_wash" },
	[17] = { ["name"] = "speedy" },
	[18] = { ["name"] = "nightly" },
	[19] = { ["name"] = "lock" },
	[20] = { ["name"] = "light" },
	[21] = { ["name"] = "easy_ironing" },
	[22] = { ["name"] = "beforehand_wash" },
	[23] = { ["name"] = "super_clean_wash" },
	[24] = { ["name"] = "intelligent_wash" },
	[25] = { ["name"] = "strong_wash" },
	[26] = { ["name"] = "steam_wash" },
	[27] = { ["name"] = "fast_clean_wash" },
	[28] = { ["name"] = "disinfectant" },
	[29] = { ["name"] = "stains" },
	[30] = { ["name"] = "ultraviolet_lamp" },
	[31] = { ["name"] = "soak" },
	[32] = { ["name"] = "detergent_increment" },
	[33] = { ["name"] = "softener_increment" },
	[34] = { ["name"] = "water_quality_link" },
	[35] = { ["name"] = "remain_time" },
	[36] = {
		["name"] = "running_status",
		["value"] = {
			[0] = "off",
			[1] = "standby",
			[2] = "start",
			[3] = "pause",
			[4] = "end",
			[5] = "fault",
			[6] = "delay",
		},
	},
	[37] = { ["name"] = "progress" },
	[38] = { ["name"] = "error_code" },
	[39] = { ["name"] = "dehydration_time" },
	[40] = { ["name"] = "dehydration_time_value" },
	[41] = { ["name"] = "wash_time_value" },
	[43] = { ["name"] = "project_no" },
	[44] = { ["name"] = "water_consumption" },
	[45] = { ["name"] = "power_consumption" },
	[46] = { ["name"] = "clean_notification" },
	[47] = { ["name"] = "softener_lack" },
	[48] = { ["name"] = "detergent_lack" },
	[51] = { ["name"] = "water_radar_rinse" },
	[52] = { ["name"] = "water_radar_wash_time" },
	[53] = { ["name"] = "appointment_end_time" },
	[54] = { ["name"] = "material" },
	[58] = { ["name"] = "ai_flag" },
	[59] = { ["name"] = "custom_cycle" },
	[62] = { ["name"] = "cycle_sort_memory" },
	[64] = { ["name"] = "cycle_sync", ["valueType"] = "list" },
	[65] = { ["name"] = "detergent_density" },
	[66] = { ["name"] = "softener_density" },
	[67] = { ["name"] = "detergent_all" },
	[68] = { ["name"] = "softener_all" },
	[69] = { ["name"] = "detergent_density_all" },
	[70] = { ["name"] = "softener_density_all" },
	[71] = { ["name"] = "door_status" },
}
local function updateGlobalPropertyValueByJson(luaTable)
	if luaTable["power"] == "on" then
		paramsTable.power = BYTE_POWER_ON
	elseif luaTable["power"] == "off" then
		paramsTable.power = BYTE_POWER_OFF
	else
		paramsTable.power = 0xff
	end
	if luaTable["control_status"] == "pause" then
		paramsTable.controlWorkStatus = BYTE_CONTROL_WORK_STATUS_PAUSE
	elseif luaTable["control_status"] == "start" then
		paramsTable.controlWorkStatus = BYTE_CONTROL_WORK_STATUS_START
	else
		paramsTable.controlWorkStatus = 0xff
	end
	if luaTable[KEY_RUNNING_WORK_STATUS] == "idle" then
		paramsTable.runningWorkStatus = BYTE_RUNNING_WORK_STATUS_IDLE
	elseif luaTable[KEY_RUNNING_WORK_STATUS] == "pause" then
		paramsTable.runningWorkStatus = BYTE_RUNNING_WORK_STATUS_PAUSE
	elseif luaTable[KEY_RUNNING_WORK_STATUS] == "standby" then
		paramsTable.runningWorkStatus = BYTE_RUNNING_WORK_STATUS_STANDBY
	elseif luaTable[KEY_RUNNING_WORK_STATUS] == "start" then
		paramsTable.runningWorkStatus = BYTE_RUNNING_WORK_STATUS_START
	end
	if luaTable["mode"] == "normal" then
		paramsTable.mode = BYTE_MODE_NORMAL
	elseif luaTable["mode"] == "factory_test" then
		paramsTable.mode = BYTE_MODE_FACTORY_TEST
	elseif luaTable["mode"] == "service" then
		paramsTable.mode = BYTE_MODE_SERVICE
	elseif luaTable["mode"] == "normal_continus" then
		paramsTable.mode = BYTE_MODE_NORMAL_CONTINUS
	end
	if luaTable["program"] == "cotton" then
		paramsTable.program = 0x00
	elseif luaTable["program"] == "eco" then
		paramsTable.program = 0x01
	elseif luaTable["program"] == "fast_wash" then
		if paramsTable.deviceSubType == "14393" or paramsTable.deviceSubType == "28261" then
			paramsTable.program = 0x27
		else
			paramsTable.program = 0x02
		end
	elseif luaTable["program"] == "mixed_wash" then
		if paramsTable.deviceSubType == "14393" or paramsTable.deviceSubType == "28261" then
			paramsTable.program = 0x28
		else
			paramsTable.program = 0x03
		end
	elseif luaTable["program"] == "wool" then
		paramsTable.program = 0x05
	elseif luaTable["program"] == "ssp" then
		if paramsTable.deviceSubType == "14393" or paramsTable.deviceSubType == "28261" then
			paramsTable.program = 0x2a
		else
			paramsTable.program = 0x07
		end
	elseif luaTable["program"] == "sport_clothes" then
		paramsTable.program = 0x08
	elseif luaTable["program"] == "single_dehytration" then
		if paramsTable.deviceSubType == "14393" or paramsTable.deviceSubType == "28261" then
			paramsTable.program = 0x29
		else
			paramsTable.program = 0x09
		end
	elseif luaTable["program"] == "rinsing_dehydration" then
		paramsTable.program = 0x0A
	elseif luaTable["program"] == "big" then
		paramsTable.program = 0x0B
	elseif luaTable["program"] == "baby_clothes" then
		if paramsTable.deviceSubType == "13113" then
			paramsTable.program = 0x13
		else
			paramsTable.program = 0x0C
		end
	elseif luaTable["program"] == "down_jacket" then
		paramsTable.program = 0x0F
	elseif luaTable["program"] == "color" then
		paramsTable.program = 0x10
	elseif luaTable["program"] == "intelligent" then
		paramsTable.program = 0x11
	elseif luaTable["program"] == "quick_wash" then
		paramsTable.program = 0x12
	elseif luaTable["program"] == "shirt" then
		paramsTable.program = 0x1C
	elseif luaTable["program"] == "fiber" then
		paramsTable.program = 0x04
	elseif luaTable["program"] == "enzyme" then
		paramsTable.program = 0x06
	elseif luaTable["program"] == "underwear" then
		paramsTable.program = 0x0D
	elseif luaTable["program"] == "outdoor" then
		paramsTable.program = 0x0E
	elseif luaTable["program"] == "air_wash" then
		paramsTable.program = 0x15
	elseif luaTable["program"] == "single_drying" then
		paramsTable.program = 0x16
	elseif luaTable["program"] == "steep" then
		paramsTable.program = 0x1D
	elseif luaTable["program"] == "kids" then
		if paramsTable.deviceSubType == "14393" or paramsTable.deviceSubType == "28261" then
			paramsTable.program = 0x2b
		else
			paramsTable.program = 0x13
		end
	elseif luaTable["program"] == "water_cotton" then
		paramsTable.program = 0x14
	elseif luaTable["program"] == "fast_wash_30" then
		paramsTable.program = 0x17
	elseif luaTable["program"] == "fast_wash_60" then
		paramsTable.program = 0x18
	elseif luaTable["program"] == "water_mixed_wash" then
		paramsTable.program = 0x1F
	elseif luaTable["program"] == "water_fiber" then
		paramsTable.program = 0x20
	elseif luaTable["program"] == "water_kids" then
		paramsTable.program = 0x21
	elseif luaTable["program"] == "water_underwear" then
		paramsTable.program = 0x22
	elseif luaTable["program"] == "specialist" then
		paramsTable.program = 0x23
	elseif luaTable["program"] == "love" then
		paramsTable.program = 0xFE
	elseif luaTable["program"] == "water_intelligent" then
		paramsTable.program = 0x19
	elseif luaTable["program"] == "water_steep" then
		paramsTable.program = 0x1A
	elseif luaTable["program"] == "water_fast_wash_30" then
		paramsTable.program = 0x1B
	elseif luaTable["program"] == "new_water_cotton" then
		paramsTable.program = 0x1E
	elseif luaTable["program"] == "water_eco" then
		paramsTable.program = 0x24
	elseif luaTable["program"] == "wash_drying_60" then
		paramsTable.program = 0x25
	elseif luaTable["program"] == "self_wash_5" then
		paramsTable.program = 0x26
	elseif luaTable["program"] == "fast_wash_min" then
		paramsTable.program = 0x27
	elseif luaTable["program"] == "mixed_wash_min" then
		paramsTable.program = 0x28
	elseif luaTable["program"] == "dehydration_min" then
		paramsTable.program = 0x29
	elseif luaTable["program"] == "self_wash_min" then
		paramsTable.program = 0x2A
	elseif luaTable["program"] == "baby_clothes_min" then
		paramsTable.program = 0x2B
	elseif luaTable["program"] == "diy0" then
		paramsTable.program = 0x50
	elseif luaTable["program"] == "diy1" then
		paramsTable.program = 0x51
	elseif luaTable["program"] == "diy2" then
		paramsTable.program = 0x52
	elseif luaTable["program"] == "silk_wash" then
		paramsTable.program = 0x65
	elseif luaTable["program"] == "prevent_allergy" then
		paramsTable.program = 0x2C
	elseif luaTable["program"] == "cold_wash" then
		paramsTable.program = 0x2D
	elseif luaTable["program"] == "soft_wash" then
		paramsTable.program = 0x2E
	elseif luaTable["program"] == "remove_mite_wash" then
		paramsTable.program = 0x2F
	elseif luaTable["program"] == "water_intense_wash" then
		paramsTable.program = 0x30
	elseif luaTable["program"] == "fast_dry" then
		paramsTable.program = 0x31
	elseif luaTable["program"] == "water_outdoor" then
		paramsTable.program = 0x32
	elseif luaTable["program"] == "spring_autumn_wash" then
		paramsTable.program = 0x33
	elseif luaTable["program"] == "summer_wash" then
		paramsTable.program = 0x34
	elseif luaTable["program"] == "winter_wash" then
		paramsTable.program = 0x35
	elseif luaTable["program"] == "jean" then
		paramsTable.program = 0x36
	elseif luaTable["program"] == "new_clothes_wash" then
		paramsTable.program = 0x37
	elseif luaTable["program"] == "silk" then
		paramsTable.program = 0x38
	elseif luaTable["program"] == "insight_wash" then
		paramsTable.program = 0x39
	elseif luaTable["program"] == "fitness_clothes" then
		paramsTable.program = 0x3a
	elseif luaTable["program"] == "mink" then
		paramsTable.program = 0x3b
	elseif luaTable["program"] == "fresh_air" then
		paramsTable.program = 0x3c
	elseif luaTable["program"] == "bucket_dry" then
		paramsTable.program = 0x3d
	elseif luaTable["program"] == "jacket" then
		paramsTable.program = 0x3e
	elseif luaTable["program"] == "bath_towel" then
		paramsTable.program = 0x3f
	elseif luaTable["program"] == "night_fresh_wash" then
		paramsTable.program = 0x40
	elseif luaTable["program"] == "heart_wash" then
		paramsTable.program = 0x60
	elseif luaTable["program"] == "water_cold_wash" then
		paramsTable.program = 0x61
	elseif luaTable["program"] == "water_prevent_allergy" then
		paramsTable.program = 0x62
	elseif luaTable["program"] == "water_remove_mite_wash" then
		paramsTable.program = 0x63
	elseif luaTable["program"] == "water_ssp" then
		paramsTable.program = 0x64
	elseif luaTable["program"] == "standard" then
		paramsTable.program = 0x66
	elseif luaTable["program"] == "green_wool" then
		paramsTable.program = 0x67
	elseif luaTable["program"] == "cook_wash" then
		paramsTable.program = 0x68
	elseif luaTable["program"] == "fresh_remove_wrinkle" then
		paramsTable.program = 0x69
	elseif luaTable["program"] == "steam_sterilize_wash" then
		paramsTable.program = 0x6A
	elseif luaTable["program"] == "aromatherapy" then
		paramsTable.program = 0x6B
	elseif luaTable["program"] == "sterilize_wash" then
		paramsTable.program = 0x70
	elseif luaTable["program"] == "white_clothes_clean" then
		paramsTable.program = 0x83
	elseif luaTable["program"] == "clean_stains" then
		paramsTable.program = 0x84
	elseif luaTable["program"] == "tube_clean_all" then
		paramsTable.program = 0x85
	elseif luaTable["program"] == "no_channeling_color" then
		paramsTable.program = 0x86
	elseif luaTable["program"] == "scald_wash" then
		paramsTable.program = 0x87
	elseif luaTable["program"] == "hanfu_spring_summer" then
		paramsTable.program = 0x88
	elseif luaTable["program"] == "hanfu_autumn_winter" then
		paramsTable.program = 0x89
	elseif luaTable["program"] == "skin_care_wash" then
		paramsTable.program = 0x8b
	elseif luaTable["program"] == "hanfu_wash" then
		paramsTable.program = 0x8d
	else
		if luaTable["program"] == nil then
			paramsTable.program = 0xff
		else
			paramsTable.program = luaTable["program"]
		end
	end
	if luaTable["water_level"] == "low" then
		paramsTable.waterLevel = 0x01
	elseif luaTable["water_level"] == "mid" then
		paramsTable.waterLevel = 0x02
	elseif luaTable["water_level"] == "high" then
		paramsTable.waterLevel = 0x03
	elseif luaTable["water_level"] == "4" then
		paramsTable.waterLevel = 0x04
	elseif luaTable["water_level"] == "auto" then
		paramsTable.waterLevel = 0x05
	else
		paramsTable.waterLevel = 0xff
	end
	if luaTable["dryer"] == "0" then
		paramsTable.dryer = 0xf0
	elseif luaTable["dryer"] == "1" then
		paramsTable.dryer = 0xf1
	elseif luaTable["dryer"] == "2" then
		paramsTable.dryer = 0xf2
	elseif luaTable["dryer"] == "3" then
		paramsTable.dryer = 0xf3
	elseif luaTable["dryer"] == "4" then
		paramsTable.dryer = 0xf4
	elseif luaTable["dryer"] == "5" then
		paramsTable.dryer = 0xf5
	elseif luaTable["dryer"] == "6" then
		paramsTable.dryer = 0xf6
	elseif luaTable["dryer"] == "7" then
		paramsTable.dryer = 0xf7
	elseif luaTable["dryer"] == "8" then
		paramsTable.dryer = 0xf8
	elseif luaTable["dryer"] == "9" then
		paramsTable.dryer = 0xf9
	elseif luaTable["dryer"] == "10" then
		paramsTable.dryer = 0xfa
	elseif luaTable["dryer"] == "11" then
		paramsTable.dryer = 0xfb
	elseif luaTable["dryer"] == "12" then
		paramsTable.dryer = 0xfc
	elseif luaTable["dryer"] == "13" then
		paramsTable.dryer = 0xfd
	elseif luaTable["dryer"] == "14" then
		paramsTable.dryer = 0xfe
	else
		paramsTable.dryer = 0xff
	end
	if luaTable["soak_count"] == "1" then
		paramsTable.soakCount = 0x1f
	elseif luaTable["soak_count"] == "2" then
		paramsTable.soakCount = 0x2f
	elseif luaTable["soak_count"] == "3" then
		paramsTable.soakCount = 0x3f
	elseif luaTable["soak_count"] == "4" then
		paramsTable.soakCount = 0x4f
	elseif luaTable["soak_count"] == "5" then
		paramsTable.soakCount = 0x5f
	elseif luaTable["soak_count"] == "0" then
		paramsTable.soakCount = 0x0f
	else
		paramsTable.soakCount = 0xff
	end
	if luaTable["temperature"] == "0" then
		paramsTable.temperature = 0x01
	elseif luaTable["temperature"] == "20" then
		paramsTable.temperature = 0x02
	elseif luaTable["temperature"] == "30" then
		paramsTable.temperature = 0x03
	elseif luaTable["temperature"] == "40" then
		paramsTable.temperature = 0x04
	elseif luaTable["temperature"] == "60" then
		paramsTable.temperature = 0x05
	elseif luaTable["temperature"] == "70" then
		paramsTable.temperature = 0x07
	elseif luaTable["temperature"] == "95" then
		paramsTable.temperature = 0x06
	elseif luaTable["temperature"] == "90" then
		paramsTable.temperature = 0x08
	elseif luaTable["temperature"] == "50" then
		paramsTable.temperature = 0x09
	else
		paramsTable.temperature = 0xff
	end
	if luaTable["wash_time"] ~= nil then
		paramsTable.washTime = luaTable["wash_time"]
	else
		paramsTable.washTime = 0xff
	end
	if luaTable["dehydration_time"] ~= nil then
		paramsTable.dehydrationMin = luaTable["dehydration_time"]
	else
		paramsTable.dehydrationMin = 0xff
	end
	if luaTable["dehydration_speed"] == "0" then
		paramsTable.dehydrationSpeed = 0x00
	elseif luaTable["dehydration_speed"] == "400" then
		paramsTable.dehydrationSpeed = 0x01
	elseif luaTable["dehydration_speed"] == "600" then
		paramsTable.dehydrationSpeed = 0x02
	elseif luaTable["dehydration_speed"] == "800" then
		paramsTable.dehydrationSpeed = 0x03
	elseif luaTable["dehydration_speed"] == "1000" then
		paramsTable.dehydrationSpeed = 0x04
	elseif luaTable["dehydration_speed"] == "1200" then
		paramsTable.dehydrationSpeed = 0x05
	elseif luaTable["dehydration_speed"] == "1400" then
		paramsTable.dehydrationSpeed = 0x06
	elseif luaTable["dehydration_speed"] == "1600" then
		paramsTable.dehydrationSpeed = 0x07
	elseif luaTable["dehydration_speed"] == "1300" then
		paramsTable.dehydrationSpeed = 0x08
	else
		paramsTable.dehydrationSpeed = 0xff
	end
	if luaTable["detergent"] == "0" then
		paramsTable.detergent = 0x00
	elseif luaTable["detergent"] == "1" then
		paramsTable.detergent = 0x01
	elseif luaTable["detergent"] == "2" then
		paramsTable.detergent = 0x02
	elseif luaTable["detergent"] == "3" then
		paramsTable.detergent = 0x03
	elseif luaTable["detergent"] == "4" then
		paramsTable.detergent = 0x04
	elseif luaTable["detergent"] == "5" then
		paramsTable.detergent = 0x05
	else
		paramsTable.detergent = 0xff
	end
	if luaTable["softener"] == "0" then
		paramsTable.softener = 0x00
	elseif luaTable["softener"] == "1" then
		paramsTable.softener = 0x01
	elseif luaTable["softener"] == "2" then
		paramsTable.softener = 0x02
	elseif luaTable["softener"] == "3" then
		paramsTable.softener = 0x03
	elseif luaTable["softener"] == "4" then
		paramsTable.softener = 0x04
	elseif luaTable["softener"] == "5" then
		paramsTable.softener = 0x05
	else
		paramsTable.softener = 0xff
	end
	if luaTable["memory"] == "on" then
		paramsTable.memory = 1
	elseif luaTable["memory"] == "off" then
		paramsTable.memory = 0
	end
	if luaTable["appointment"] == "on" then
		paramsTable.appointment = 1
		if luaTable["appointment_time"] ~= nil then
			paramsTable.appointment_time_low_byte = bit.band(luaTable["appointment_time"], 0x00ff)
			paramsTable.appointment_time_high_byte = bit.rshift(bit.band(luaTable["appointment_time"], 0xff00), 8)
		end
	elseif luaTable["appointment"] == "off" then
		paramsTable.appointment = 0
		if luaTable["appointment_time"] ~= nil then
			paramsTable.appointment_time_low_byte = 0
			paramsTable.appointment_time_high_byte = 0
		else
			paramsTable.appointment_time_low_byte = 0xff
			paramsTable.appointment_time_high_byte = 0xff
		end
	else
		paramsTable.appointment_time_low_byte = 0xff
		paramsTable.appointment_time_high_byte = 0xff
	end
	if luaTable["spray_wash"] == "on" then
		paramsTable.spray_wash = 1
	elseif luaTable["spray_wash"] == "off" then
		paramsTable.spray_wash = 0
	end
	if luaTable["nightly"] == "on" then
		paramsTable.nightly = 1
	elseif luaTable["nightly"] == "off" then
		paramsTable.nightly = 0
	end
	if luaTable["old_speedy"] == "on" then
		paramsTable.old_speedy = 1
	elseif luaTable["old_speedy"] == "off" then
		paramsTable.old_speedy = 0
	end
	if luaTable["lock"] == "on" then
		paramsTable.lock = 1
	elseif luaTable["lock"] == "off" then
		paramsTable.lock = 0
	end
	if luaTable["down_light"] == "on" then
		paramsTable.down_light = 1
	elseif luaTable["down_light"] == "off" then
		paramsTable.down_light = 0
	end
	if luaTable["easy_ironing"] == "on" then
		paramsTable.easy_ironing = 1
	elseif luaTable["easy_ironing"] == "off" then
		paramsTable.easy_ironing = 0
	end
	paramsTable.stains = tonumber(luaTable["stains"])
	if paramsTable.stains == nil then
		paramsTable.stains = 0xff
	end
	if luaTable["dirty_degree"] == "0" then
		paramsTable.dirty_degree = 0x00
	elseif luaTable["dirty_degree"] == "1" then
		paramsTable.dirty_degree = 0x01
	elseif luaTable["dirty_degree"] == "2" then
		paramsTable.dirty_degree = 0x02
	elseif luaTable["dirty_degree"] == "3" then
		paramsTable.dirty_degree = 0x03
	elseif luaTable["dirty_degree"] == "4" then
		paramsTable.dirty_degree = 0x04
	else
		paramsTable.dirty_degree = 0xff
	end
	if luaTable["add_rinse"] == "0" then
		paramsTable.add_rinse = 0
	elseif luaTable["add_rinse"] == "1" then
		paramsTable.add_rinse = 1
	else
		paramsTable.add_rinse = 3
	end
	if luaTable["ultraviolet_lamp"] == "0" then
		paramsTable.ultraviolet_lamp = 0
	elseif luaTable["ultraviolet_lamp"] == "1" then
		paramsTable.ultraviolet_lamp = 1
	else
		paramsTable.ultraviolet_lamp = 3
	end
	if luaTable["eye_wash"] == "0" then
		paramsTable.eye_wash = 0
	elseif luaTable["eye_wash"] == "1" then
		paramsTable.eye_wash = 1
	else
		paramsTable.eye_wash = 3
	end
	if luaTable["microbubble"] == "0" then
		paramsTable.microbubble = 0
	elseif luaTable["microbubble"] == "1" then
		paramsTable.microbubble = 1
	else
		paramsTable.microbubble = 3
	end
	if luaTable["wind_dispel"] == "0" then
		paramsTable.wind_dispel = 0
	elseif luaTable["wind_dispel"] == "1" then
		paramsTable.wind_dispel = 1
	else
		paramsTable.wind_dispel = 3
	end
	if luaTable["water_plus"] == "0" then
		paramsTable.water_plus = 0
	elseif luaTable["water_plus"] == "1" then
		paramsTable.water_plus = 1
	else
		paramsTable.water_plus = 3
	end
	if luaTable["silent"] == "0" then
		paramsTable.silent = 0
	elseif luaTable["silent"] == "1" then
		paramsTable.silent = 1
	else
		paramsTable.silent = 3
	end
	if luaTable["speedy"] == "off" then
		paramsTable.speedy = 0
	elseif luaTable["speedy"] == "on" then
		paramsTable.speedy = 1
	else
		paramsTable.speedy = 3
	end
	if luaTable["active_oxygen"] == "0" then
		paramsTable.active_oxygen = 0
	elseif luaTable["active_oxygen"] == "1" then
		paramsTable.active_oxygen = 1
	else
		paramsTable.active_oxygen = 3
	end
	if luaTable["ai"] == "0" then
		paramsTable.ai = 0
	elseif luaTable["ai"] == "1" then
		paramsTable.ai = 1
	else
		paramsTable.ai = 3
	end
	if luaTable["disinfectant"] == "0" then
		paramsTable.disinfectant = 0
	elseif luaTable["disinfectant"] == "1" then
		paramsTable.disinfectant = 1
	else
		paramsTable.disinfectant = 3
	end
	if luaTable["beforehand_wash"] == "on" then
		paramsTable.beforehand_wash = 1
	elseif luaTable["beforehand_wash"] == "off" then
		paramsTable.beforehand_wash = 0
	end
	if luaTable["super_clean_wash"] == "on" then
		paramsTable.super_clean_wash = 1
	elseif luaTable["super_clean_wash"] == "off" then
		paramsTable.super_clean_wash = 0
	end
	if luaTable["intelligent_wash"] == "on" then
		paramsTable.intelligent_wash = 1
	elseif luaTable["intelligent_wash"] == "off" then
		paramsTable.intelligent_wash = 0
	end
	if luaTable["strong_wash"] == "on" then
		paramsTable.strong_wash = 1
	elseif luaTable["strong_wash"] == "off" then
		paramsTable.strong_wash = 0
	end
	if luaTable["steam_wash"] == "on" then
		paramsTable.steam_wash = 1
	elseif luaTable["steam_wash"] == "off" then
		paramsTable.steam_wash = 0
	end
	if luaTable["fast_clean_wash"] == "on" then
		paramsTable.fast_clean_wash = 1
	elseif luaTable["fast_clean_wash"] == "off" then
		paramsTable.fast_clean_wash = 0
	end
	if luaTable["soak"] == "on" then
		paramsTable.soak = 1
	elseif luaTable["soak"] == "off" then
		paramsTable.soak = 0
	end
	paramsTable.protocol_v = 1
	if luaTable["protocol_v"] ~= nil then
		paramsTable.protocol_v = luaTable["protocol_v"]
	end
	if luaTable["cloud_cycle_low"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_low"] = luaTable["cloud_cycle_low"]
	end
	if luaTable["cloud_cycle_high"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_high"] = luaTable["cloud_cycle_high"]
	end
	if luaTable["cloud_cycle_jiepai1"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai1"] = luaTable["cloud_cycle_jiepai1"]
	end
	if luaTable["cloud_cycle_jiepai2"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai2"] = luaTable["cloud_cycle_jiepai2"]
	end
	if luaTable["cloud_cycle_jiepai3"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai3"] = luaTable["cloud_cycle_jiepai3"]
	end
	if luaTable["cloud_cycle_jiepai4"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai4"] = luaTable["cloud_cycle_jiepai4"]
	end
	if luaTable["cloud_cycle_jiepai_time1"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai_time1"] = luaTable["cloud_cycle_jiepai_time1"]
	end
	if luaTable["cloud_cycle_jiepai_time2"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai_time2"] = luaTable["cloud_cycle_jiepai_time2"]
	end
	if luaTable["cloud_cycle_jiepai_time3"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai_time3"] = luaTable["cloud_cycle_jiepai_time3"]
	end
	if luaTable["cloud_cycle_jiepai_time4"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["cloud_cycle_jiepai_time4"] = luaTable["cloud_cycle_jiepai_time4"]
	end
	if luaTable["customize_machine_cycle"] ~= nil then
		paramsTable.protocol_v = 2
		cloud_cycle["customize_machine_cycle"] = luaTable["customize_machine_cycle"]
	end
	if luaTable["detergent_density"] ~= nil then
		protocolV2Table["detergent_density"] = luaTable["detergent_density"]
	end
	if luaTable["softener_density"] ~= nil then
		protocolV2Table["softener_density"] = luaTable["softener_density"]
	end
	if luaTable["detergent_global"] ~= nil then
		protocolV2Table["detergent_global"] = luaTable["detergent_global"]
	end
	if luaTable["softener_global"] ~= nil then
		protocolV2Table["softener_global"] = luaTable["softener_global"]
	end
	if luaTable["detergent_density_global"] ~= nil then
		protocolV2Table["detergent_density_global"] = luaTable["detergent_density_global"]
	end
	if luaTable["softener_density_global"] ~= nil then
		protocolV2Table["softener_density_global"] = luaTable["softener_density_global"]
	end
	if luaTable["season"] ~= nil then
		protocolV2Table["season"] = luaTable["season"]
	else
		protocolV2Table["season"] = nil
	end
	if luaTable["keep_link"] ~= nil then
		protocolV2Table["keep_link"] = luaTable["keep_link"]
	else
		protocolV2Table["keep_link"] = nil
	end
	if luaTable["cycle_memory"] == "on" then
		protocolV2Table["cycle_memory"] = 1
	elseif luaTable["cycle_memory"] == "off" then
		protocolV2Table["cycle_memory"] = 0
	else
		protocolV2Table["cycle_memory"] = 3
	end
	if luaTable["clear_flocks_wash_count"] == "on" then
		protocolV2Table["clear_flocks_wash_count"] = 1
	else
		protocolV2Table["clear_flocks_wash_count"] = 3
	end
	if luaTable["flocks_switcher"] == "on" then
		protocolV2Table["flocks_switcher"] = 1
	elseif luaTable["flocks_switcher"] == "off" then
		protocolV2Table["flocks_switcher"] = 0
	else
		protocolV2Table["flocks_switcher"] = 3
	end
	if luaTable["fresh_anion_switch"] == "on" then
		protocolV2Table["fresh_anion_switch"] = 1
	elseif luaTable["fresh_anion_switch"] == "off" then
		protocolV2Table["fresh_anion_switch"] = 0
	else
		protocolV2Table["fresh_anion_switch"] = 3
	end
	if luaTable["fresh_air_time"] ~= nil then
		protocolV2Table["fresh_air_time"] = luaTable["fresh_air_time"]
	else
		protocolV2Table["fresh_air_time"] = nil
	end
	if luaTable["flocks_remind_period"] ~= nil then
		protocolV2Table["flocks_remind_period"] = luaTable["flocks_remind_period"]
	else
		protocolV2Table["flocks_remind_period"] = nil
	end
end
local function updateGlobalPropertyValueByByte(messageBytes)
	if #messageBytes == 0 then
		return nil
	end
	if dataType == "0202" or dataType == "0303" or dataType == "0404" then
		paramsTable.power = messageBytes[1]
		paramsTable.runningWorkStatus = messageBytes[2]
		paramsTable.mode = messageBytes[3]
		paramsTable.program = messageBytes[4]
		paramsTable.waterLevel = messageBytes[5]
		paramsTable.dryer = bit.band(messageBytes[6], 0x0F)
		paramsTable.soakCount = bit.rshift(bit.band(messageBytes[6], 0xF0), 4)
		paramsTable.temperature = messageBytes[7]
		paramsTable.dehydrationSpeed = messageBytes[8]
		paramsTable.washTime = messageBytes[9]
		paramsTable.dehydrationMin = messageBytes[10]
		paramsTable.detergent = messageBytes[11]
		paramsTable.softener = messageBytes[12]
		paramsTable.byte13 = messageBytes[13]
		paramsTable.appointment_time_low_byte = messageBytes[14]
		paramsTable.appointment_time_high_byte = messageBytes[15]
		paramsTable.progress = messageBytes[16]
		paramsTable.remainTime = messageBytes[17] + bit.lshift(messageBytes[18], 8)
		paramsTable.byte21 = messageBytes[21]
		paramsTable.byte22 = messageBytes[22]
		paramsTable.device_software_version = messageBytes[23]
		if messageBytes[24] ~= nil then
			paramsTable.errorCode = messageBytes[24]
		end
		if messageBytes[25] ~= nil then
			paramsTable.byte16 = messageBytes[25]
		end
		paramsTable.stains = messageBytes[26]
		paramsTable.wash_time_value = messageBytes[27]
		paramsTable.dehydration_time_value = messageBytes[28]
		paramsTable.byte29 = messageBytes[29]
		paramsTable.dirty_degree = messageBytes[30]
		paramsTable.expertStep = messageBytes[19]
		if messageBytes[31] ~= nil then
			paramsTable.byte31 = messageBytes[31]
		end
		if messageBytes[36] ~= nil then
			cloud_cycle["cloud_cycle_low"] = messageBytes[36]
		end
		if messageBytes[37] ~= nil then
			cloud_cycle["cloud_cycle_high"] = messageBytes[37]
		end
		if messageBytes[38] ~= nil then
			cloud_cycle["cloud_cycle_jiepai1"] = messageBytes[38]
		end
		if messageBytes[39] ~= nil then
			cloud_cycle["cloud_cycle_jiepai2"] = messageBytes[39]
		end
		if messageBytes[40] ~= nil then
			cloud_cycle["cloud_cycle_jiepai3"] = messageBytes[40]
		end
		if messageBytes[41] ~= nil then
			cloud_cycle["cloud_cycle_jiepai4"] = messageBytes[41]
		end
		if messageBytes[42] ~= nil then
			cloud_cycle["cloud_cycle_jiepai_time1"] = messageBytes[42]
		end
		if messageBytes[43] ~= nil then
			cloud_cycle["cloud_cycle_jiepai_time2"] = messageBytes[43]
		end
		if messageBytes[44] ~= nil then
			cloud_cycle["cloud_cycle_jiepai_time3"] = messageBytes[44]
		end
		if messageBytes[45] ~= nil then
			cloud_cycle["cloud_cycle_jiepai_time4"] = messageBytes[45]
		end
		if messageBytes[46] ~= nil then
			cloud_cycle["customize_machine_cycle"] = messageBytes[46]
		end
		if messageBytes[47] ~= nil then
			protocolV2Table["detergent_density"] = messageBytes[47]
		end
		if messageBytes[48] ~= nil then
			protocolV2Table["softener_density"] = messageBytes[48]
		end
		if messageBytes[49] ~= nil then
			protocolV2Table["detergent_global"] = messageBytes[49]
		end
		if messageBytes[50] ~= nil then
			protocolV2Table["softener_global"] = messageBytes[50]
		end
		if messageBytes[51] ~= nil then
			protocolV2Table["detergent_density_global"] = messageBytes[51]
		end
		if messageBytes[52] ~= nil then
			protocolV2Table["softener_density_global"] = messageBytes[52]
		end
		if messageBytes[53] ~= nil then
			protocolV2Table["season"] = messageBytes[53]
		end
		if messageBytes[54] ~= nil then
			protocolV2Table["keep_link"] = messageBytes[54]
		end
		if messageBytes[55] ~= nil then
			paramsTable.byte55 = messageBytes[55]
		end
		if messageBytes[56] ~= nil then
			protocolV2Table["flocks_remind_period"] = messageBytes[56]
		end
		if messageBytes[57] ~= nil then
			protocolV2Table["flocks_wash_count"] = messageBytes[57]
		end
		if messageBytes[58] ~= nil then
			protocolV2Table["fresh_air_time"] = messageBytes[58]
		end
	elseif dataType == "04ca" or dataType == "03ca" or dataType == "02ca" then
		local ca_start_offset = 23
		while ca_start_offset <= #binData - 2 do
			local type = string.sub(binData, ca_start_offset, ca_start_offset + 1)
			local length = string.sub(binData, ca_start_offset + 2, ca_start_offset + 3)
			local value = string.sub(binData, ca_start_offset + 4, ca_start_offset + 4 + 2 * length - 1)
			if type == "02" then
				local valueList = {}
				local j = 1
				local listIndex = 1
				while j <= length * 2 do
					valueList[listIndex] = tonumber(string.sub(value, j, j + 1), 16)
					j = j + 2
					listIndex = listIndex + 1
				end
				caMap["ca_voice_volume"] = valueList
			elseif type == "03" then
				caMap["ca_voice_type"] = tonumber(value, 16)
			elseif type == "04" then
				caMap["ca_cycle_recommend"] = tonumber(value, 16)
			elseif type == "05" then
				caMap["ca_voice_not_disturb_switch"] = tonumber(value, 16)
			elseif type == "06" then
				local valueList = {}
				local j = 1
				local listIndex = 1
				while j <= length * 2 do
					valueList[listIndex] = tonumber(string.sub(value, j, j + 1), 16)
					j = j + 2
					listIndex = listIndex + 1
				end
				caMap["ca_voice_not_disturb_start"] = valueList
			elseif type == "07" then
				local valueList = {}
				local j = 1
				local listIndex = 1
				while j <= length * 2 do
					valueList[listIndex] = tonumber(string.sub(value, j, j + 1), 16)
					j = j + 2
					listIndex = listIndex + 1
				end
				caMap["ca_voice_not_disturb_end"] = valueList
			elseif type == "09" then
				caMap["ca_keep_fresh_follow_up_cycle"] = tonumber(value, 16)
			elseif type == "0a" then
				caMap["ca_voice_colour"] = tonumber(value, 16)
			elseif type == "0c" then
				caMap["ca_auto_door_switch"] = tonumber(value, 16)
			elseif type == "d2" then
				caMap["ca_dirty_level"] = tonumber(value, 16)
			elseif type == "d3" then
				caMap["ca_care_level"] = tonumber(value, 16)
			elseif type == "d4" then
				caMap["ca_cloud_program_status"] = tonumber(value, 16)
			elseif type == "dd" then
				caMap["ca_cvv"] = tonumber(value, 16)
			elseif type == "de" then
				caMap["ca_infrared_door"] = tonumber(value, 16)
			elseif type == "e3" then
				caMap["ca_cycle_sort_memory"] = tonumber(value, 16)
			elseif type == "e4" then
				local valueList = {}
				local j = 1
				local listIndex = 1
				while j <= length * 2 do
					valueList[listIndex] = tonumber(string.sub(value, j, j + 1), 16)
					j = j + 2
					listIndex = listIndex + 1
				end
				caMap["ca_cycle_sync"] = valueList
			elseif type == "e5" then
				caMap["ca_refreshing"] = tonumber(value, 16)
			elseif type == "e6" then
				caMap["ca_wash_dry_link"] = tonumber(value, 16)
			elseif type == "e8" then
				caMap["ca_detergent_lack_threshold"] = tonumber(value, 16)
			elseif type == "e9" then
				caMap["ca_softener_lack_threshold"] = tonumber(value, 16)
			elseif type == "eb" then
				caMap["ca_smart_line"] = tonumber(value, 16)
			elseif type == "ea" then
				caMap["ca_tube_clean_time"] = tonumber(value, 16)
			elseif type == "ec" then
				caMap["ca_default_anion_switch"] = tonumber(value, 16)
			elseif type == "ef" then
				caMap["ca_detergent_lack"] = tonumber(value, 16)
			elseif type == "f1" then
				caMap["ca_softner_lack"] = tonumber(value, 16)
			elseif type == "ee" then
				local valueList = {}
				local j = 1
				local listIndex = 1
				while j <= length * 2 do
					valueList[listIndex] = tonumber(string.sub(value, j, j + 1), 16)
					j = j + 2
					listIndex = listIndex + 1
				end
				caMap["ca_location_code"] = valueList
			elseif type == "f2" then
				local valueList = {}
				local j = 1
				local listIndex = 1
				while j <= length * 2 do
					valueList[listIndex] = tonumber(string.sub(value, j, j + 1), 16)
					j = j + 2
					listIndex = listIndex + 1
				end
				caMap["running_prpgress_detail"] = valueList
			end
			ca_start_offset = ca_start_offset + 4 + 2 * length
		end
	elseif dataType == "0405" then
		paramsTable.water_consumption = 256 * messageBytes[2] + messageBytes[1]
		paramsTable.power_consumption = 256 * messageBytes[4] + messageBytes[3]
		paramsTable.clean_notification = messageBytes[7]
		paramsTable.fresh_air = messageBytes[17]
	end
end
local function assembleJsonByGlobalProperty()
	local streams = {}
	streams["version"] = VALUE_VERSION
	if paramsTable.power == BYTE_POWER_ON then
		streams["power"] = "on"
	elseif paramsTable.power == BYTE_POWER_OFF then
		streams["power"] = "off"
	end
	if paramsTable.runningWorkStatus == BYTE_RUNNING_WORK_STATUS_START then
		streams[KEY_RUNNING_WORK_STATUS] = "start"
	elseif paramsTable.runningWorkStatus == BYTE_RUNNING_WORK_STATUS_PAUSE then
		if paramsTable.errorCode ~= 0 then
			streams[KEY_RUNNING_WORK_STATUS] = "fault"
		else
			streams[KEY_RUNNING_WORK_STATUS] = "pause"
		end
	elseif paramsTable.runningWorkStatus == BYTE_RUNNING_WORK_STATUS_STANDBY then
		streams[KEY_RUNNING_WORK_STATUS] = "standby"
	elseif paramsTable.runningWorkStatus == BYTE_RUNNING_WORK_STATUS_END then
		streams[KEY_RUNNING_WORK_STATUS] = "end"
	elseif paramsTable.runningWorkStatus == BYTE_RUNNING_WORK_STATUS_FAULT then
		streams[KEY_RUNNING_WORK_STATUS] = "fault"
	elseif paramsTable.runningWorkStatus == BYTE_RUNNING_WORK_STATUS_DELAY then
		streams[KEY_RUNNING_WORK_STATUS] = "delay"
	elseif paramsTable.runningWorkStatus == BYTE_RUNNING_WORK_STATUS_IDLE then
		streams[KEY_RUNNING_WORK_STATUS] = "idle"
	end
	if paramsTable.mode == BYTE_MODE_NORMAL then
		streams["mode"] = "normal"
	elseif paramsTable.mode == BYTE_MODE_FACTORY_TEST then
		streams["mode"] = "factory_test"
	elseif paramsTable.mode == BYTE_MODE_SERVICE then
		streams["mode"] = "service"
	elseif paramsTable.mode == BYTE_MODE_NORMAL_CONTINUS then
		streams["mode"] = "normal_continus"
	end
	if paramsTable.program == 0x00 then
		streams["program"] = "cotton"
	elseif paramsTable.program == 0x01 then
		streams["program"] = "eco"
	elseif paramsTable.program == 0x02 then
		streams["program"] = "fast_wash"
	elseif paramsTable.program == 0x03 then
		streams["program"] = "mixed_wash"
	elseif paramsTable.program == 0x05 then
		streams["program"] = "wool"
	elseif paramsTable.program == 0x07 then
		streams["program"] = "ssp"
	elseif paramsTable.program == 0x08 then
		streams["program"] = "sport_clothes"
	elseif paramsTable.program == 0x09 then
		streams["program"] = "single_dehytration"
	elseif paramsTable.program == 0x0A then
		streams["program"] = "rinsing_dehydration"
	elseif paramsTable.program == 0x0B then
		streams["program"] = "big"
	elseif paramsTable.program == 0x0C then
		streams["program"] = "baby_clothes"
	elseif paramsTable.program == 0x0F then
		streams["program"] = "down_jacket"
	elseif paramsTable.program == 0x10 then
		streams["program"] = "color"
	elseif paramsTable.program == 0x11 then
		streams["program"] = "intelligent"
	elseif paramsTable.program == 0x12 then
		streams["program"] = "quick_wash"
	elseif paramsTable.program == 0x1C then
		streams["program"] = "shirt"
	elseif paramsTable.program == 0x04 then
		streams["program"] = "fiber"
	elseif paramsTable.program == 0x06 then
		streams["program"] = "enzyme"
	elseif paramsTable.program == 0x0D then
		streams["program"] = "underwear"
	elseif paramsTable.program == 0x0E then
		streams["program"] = "outdoor"
	elseif paramsTable.program == 0x15 then
		streams["program"] = "air_wash"
	elseif paramsTable.program == 0x16 then
		streams["program"] = "single_drying"
	elseif paramsTable.program == 0x1D then
		streams["program"] = "steep"
	elseif paramsTable.program == 0x13 then
		if paramsTable.deviceSubType == "13113" then
			streams["program"] = "baby_clothes"
		else
			streams["program"] = "kids"
		end
	elseif paramsTable.program == 0x14 then
		streams["program"] = "water_cotton"
	elseif paramsTable.program == 0x17 then
		streams["program"] = "fast_wash_30"
	elseif paramsTable.program == 0x18 then
		streams["program"] = "fast_wash_60"
	elseif paramsTable.program == 0x1F then
		streams["program"] = "water_mixed_wash"
	elseif paramsTable.program == 0x20 then
		streams["program"] = "water_fiber"
	elseif paramsTable.program == 0x21 then
		streams["program"] = "water_kids"
	elseif paramsTable.program == 0x22 then
		streams["program"] = "water_underwear"
	elseif paramsTable.program == 0x23 then
		streams["program"] = "specialist"
	elseif paramsTable.program == 0xFE then
		streams["program"] = "love"
	elseif paramsTable.program == 0x19 then
		streams["program"] = "water_intelligent"
	elseif paramsTable.program == 0x1A then
		streams["program"] = "water_steep"
	elseif paramsTable.program == 0x1B then
		streams["program"] = "water_fast_wash_30"
	elseif paramsTable.program == 0x1E then
		streams["program"] = "new_water_cotton"
	elseif paramsTable.program == 0x24 then
		streams["program"] = "water_eco"
	elseif paramsTable.program == 0x25 then
		streams["program"] = "wash_drying_60"
	elseif paramsTable.program == 0x26 then
		streams["program"] = "self_wash_5"
	elseif paramsTable.program == 0x27 then
		streams["program"] = "fast_wash_min"
	elseif paramsTable.program == 0x28 then
		streams["program"] = "mixed_wash_min"
	elseif paramsTable.program == 0x29 then
		streams["program"] = "dehydration_min"
	elseif paramsTable.program == 0x2A then
		streams["program"] = "self_wash_min"
	elseif paramsTable.program == 0x2B then
		streams["program"] = "baby_clothes_min"
	elseif paramsTable.program == 0x50 then
		streams["program"] = "diy0"
	elseif paramsTable.program == 0x51 then
		streams["program"] = "diy1"
	elseif paramsTable.program == 0x52 then
		streams["program"] = "diy2"
	elseif paramsTable.program == 0x65 then
		streams["program"] = "silk_wash"
	elseif paramsTable.program == 0x2C then
		streams["program"] = "prevent_allergy"
	elseif paramsTable.program == 0x2D then
		streams["program"] = "cold_wash"
	elseif paramsTable.program == 0x2E then
		streams["program"] = "soft_wash"
	elseif paramsTable.program == 0x2F then
		streams["program"] = "remove_mite_wash"
	elseif paramsTable.program == 0x30 then
		streams["program"] = "water_intense_wash"
	elseif paramsTable.program == 0x31 then
		streams["program"] = "fast_dry"
	elseif paramsTable.program == 0x32 then
		streams["program"] = "water_outdoor"
	elseif paramsTable.program == 0x33 then
		streams["program"] = "spring_autumn_wash"
	elseif paramsTable.program == 0x34 then
		streams["program"] = "summer_wash"
	elseif paramsTable.program == 0x35 then
		streams["program"] = "winter_wash"
	elseif paramsTable.program == 0x36 then
		streams["program"] = "jean"
	elseif paramsTable.program == 0x37 then
		streams["program"] = "new_clothes_wash"
	elseif paramsTable.program == 0x38 then
		streams["program"] = "silk"
	elseif paramsTable.program == 0x39 then
		streams["program"] = "insight_wash"
	elseif paramsTable.program == 0x3a then
		streams["program"] = "fitness_clothes"
	elseif paramsTable.program == 0x3b then
		streams["program"] = "mink"
	elseif paramsTable.program == 0x3c then
		streams["program"] = "fresh_air"
	elseif paramsTable.program == 0x3d then
		streams["program"] = "bucket_dry"
	elseif paramsTable.program == 0x3e then
		streams["program"] = "jacket"
	elseif paramsTable.program == 0x3f then
		streams["program"] = "bath_towel"
	elseif paramsTable.program == 0x40 then
		streams["program"] = "night_fresh_wash"
	elseif paramsTable.program == 0x60 then
		streams["program"] = "heart_wash"
	elseif paramsTable.program == 0x61 then
		streams["program"] = "water_cold_wash"
	elseif paramsTable.program == 0x62 then
		streams["program"] = "water_prevent_allergy"
	elseif paramsTable.program == 0x63 then
		streams["program"] = "water_remove_mite_wash"
	elseif paramsTable.program == 0x64 then
		streams["program"] = "water_ssp"
	elseif paramsTable.program == 0x66 then
		streams["program"] = "standard"
	elseif paramsTable.program == 0x67 then
		streams["program"] = "green_wool"
	elseif paramsTable.program == 0x68 then
		streams["program"] = "cook_wash"
	elseif paramsTable.program == 0x69 then
		streams["program"] = "fresh_remove_wrinkle"
	elseif paramsTable.program == 0x6A then
		streams["program"] = "steam_sterilize_wash"
	elseif paramsTable.program == 0x6B then
		streams["program"] = "aromatherapy"
	elseif paramsTable.program == 0x70 then
		streams["program"] = "sterilize_wash"
	elseif paramsTable.program == 0x83 then
		streams["program"] = "white_clothes_clean"
	elseif paramsTable.program == 0x84 then
		streams["program"] = "clean_stains"
	elseif paramsTable.program == 0x85 then
		streams["program"] = "tube_clean_all"
	elseif paramsTable.program == 0x86 then
		streams["program"] = "no_channeling_color"
	elseif paramsTable.program == 0x87 then
		streams["program"] = "scald_wash"
	elseif paramsTable.program == 0x88 then
		streams["program"] = "hanfu_spring_summer"
	elseif paramsTable.program == 0x89 then
		streams["program"] = "hanfu_autumn_winter"
	elseif paramsTable.program == 0x8b then
		streams["program"] = "skin_care_wash"
	elseif paramsTable.program == 0x8d then
		streams["program"] = "hanfu_wash"
	else
		streams["program"] = paramsTable.program
	end
	if paramsTable.waterLevel == 0x01 then
		streams["water_level"] = "low"
	elseif paramsTable.waterLevel == 0x02 then
		streams["water_level"] = "mid"
	elseif paramsTable.waterLevel == 0x03 then
		streams["water_level"] = "high"
	elseif paramsTable.waterLevel == 0x05 then
		streams["water_level"] = "auto"
	else
		streams["water_level"] = tostring(paramsTable.waterLevel)
	end
	if paramsTable.dryer == 0x00 then
		streams["dryer"] = "0"
	elseif paramsTable.dryer == 0x01 then
		streams["dryer"] = "1"
	elseif paramsTable.dryer == 0x02 then
		streams["dryer"] = "2"
	elseif paramsTable.dryer == 0x03 then
		streams["dryer"] = "3"
	elseif paramsTable.dryer == 0x04 then
		streams["dryer"] = "4"
	elseif paramsTable.dryer == 0x05 then
		streams["dryer"] = "5"
	elseif paramsTable.dryer == 0x06 then
		streams["dryer"] = "6"
	elseif paramsTable.dryer == 0x07 then
		streams["dryer"] = "7"
	elseif paramsTable.dryer == 0x08 then
		streams["dryer"] = "8"
	elseif paramsTable.dryer == 0x09 then
		streams["dryer"] = "9"
	elseif paramsTable.dryer == 0x0a then
		streams["dryer"] = "10"
	elseif paramsTable.dryer == 0x0b then
		streams["dryer"] = "11"
	elseif paramsTable.dryer == 0x0c then
		streams["dryer"] = "12"
	elseif paramsTable.dryer == 0x0d then
		streams["dryer"] = "13"
	elseif paramsTable.dryer == 0x0e then
		streams["dryer"] = "14"
	end
	if paramsTable.soakCount == 0x01 then
		streams["soak_count"] = "1"
	elseif paramsTable.soakCount == 0x02 then
		streams["soak_count"] = "2"
	elseif paramsTable.soakCount == 0x03 then
		streams["soak_count"] = "3"
	elseif paramsTable.soakCount == 0x04 then
		streams["soak_count"] = "4"
	elseif paramsTable.soakCount == 0x05 then
		streams["soak_count"] = "5"
	elseif paramsTable.soakCount == 0x00 then
		streams["soak_count"] = "0"
	else
		streams["soak_count"] = "invalid"
	end
	if paramsTable.temperature == 0x01 then
		streams["temperature"] = "0"
	elseif paramsTable.temperature == 0x02 then
		streams["temperature"] = "20"
	elseif paramsTable.temperature == 0x03 then
		streams["temperature"] = "30"
	elseif paramsTable.temperature == 0x04 then
		streams["temperature"] = "40"
	elseif paramsTable.temperature == 0x05 then
		streams["temperature"] = "60"
	elseif paramsTable.temperature == 0x06 then
		streams["temperature"] = "95"
	elseif paramsTable.temperature == 0x07 then
		streams["temperature"] = "70"
	elseif paramsTable.temperature == 0x08 then
		streams["temperature"] = "90"
	elseif paramsTable.temperature == 0x09 then
		streams["temperature"] = "50"
	else
		streams["temperature"] = "invalid"
	end
	streams["wash_time"] = paramsTable.washTime
	streams["dehydration_time"] = paramsTable.dehydrationMin
	streams["wash_time_value"] = paramsTable.wash_time_value
	streams["dehydration_time_value"] = paramsTable.dehydration_time_value
	if cloud_cycle["cloud_cycle_low"] ~= nil then
		streams["cloud_cycle_low"] = cloud_cycle["cloud_cycle_low"]
	end
	if cloud_cycle["cloud_cycle_high"] ~= nil then
		streams["cloud_cycle_high"] = cloud_cycle["cloud_cycle_high"]
	end
	if cloud_cycle["cloud_cycle_jiepai_time1"] ~= nil then
		streams["cloud_cycle_jiepai_time1"] = cloud_cycle["cloud_cycle_jiepai_time1"]
	end
	if cloud_cycle["cloud_cycle_jiepai_time2"] ~= nil then
		streams["cloud_cycle_jiepai_time2"] = cloud_cycle["cloud_cycle_jiepai_time2"]
	end
	if cloud_cycle["cloud_cycle_jiepai_time3"] ~= nil then
		streams["cloud_cycle_jiepai_time3"] = cloud_cycle["cloud_cycle_jiepai_time3"]
	end
	if cloud_cycle["cloud_cycle_jiepai_time4"] ~= nil then
		streams["cloud_cycle_jiepai_time4"] = cloud_cycle["cloud_cycle_jiepai_time4"]
	end
	if cloud_cycle["cloud_cycle_jiepai1"] ~= nil then
		streams["cloud_cycle_jiepai1"] = cloud_cycle["cloud_cycle_jiepai1"]
	end
	if cloud_cycle["cloud_cycle_jiepai2"] ~= nil then
		streams["cloud_cycle_jiepai2"] = cloud_cycle["cloud_cycle_jiepai2"]
	end
	if cloud_cycle["cloud_cycle_jiepai3"] ~= nil then
		streams["cloud_cycle_jiepai3"] = cloud_cycle["cloud_cycle_jiepai3"]
	end
	if cloud_cycle["cloud_cycle_jiepai4"] ~= nil then
		streams["cloud_cycle_jiepai4"] = cloud_cycle["cloud_cycle_jiepai4"]
	end
	if cloud_cycle["customize_machine_cycle"] ~= nil then
		streams["customize_machine_cycle"] = cloud_cycle["customize_machine_cycle"]
	end
	if protocolV2Table["detergent_density"] ~= nil then
		streams["detergent_density"] = protocolV2Table["detergent_density"]
	end
	if protocolV2Table["softener_density"] ~= nil then
		streams["softener_density"] = protocolV2Table["softener_density"]
	end
	if protocolV2Table["detergent_global"] ~= nil then
		streams["detergent_global"] = protocolV2Table["detergent_global"]
	end
	if protocolV2Table["softener_global"] ~= nil then
		streams["softener_global"] = protocolV2Table["softener_global"]
	end
	if protocolV2Table["detergent_density_global"] ~= nil then
		streams["detergent_density_global"] = protocolV2Table["detergent_density_global"]
	end
	if protocolV2Table["softener_density_global"] ~= nil then
		streams["softener_density_global"] = protocolV2Table["softener_density_global"]
	end
	if protocolV2Table["season"] ~= nil then
		streams["season"] = protocolV2Table["season"]
	end
	if protocolV2Table["flocks_remind_period"] ~= nil then
		streams["flocks_remind_period"] = protocolV2Table["flocks_remind_period"]
	end
	if protocolV2Table["flocks_wash_count"] ~= nil then
		streams["flocks_wash_count"] = protocolV2Table["flocks_wash_count"]
	end
	if protocolV2Table["fresh_air_time"] ~= nil then
		streams["fresh_air_time"] = protocolV2Table["fresh_air_time"]
	end
	if paramsTable.dehydrationSpeed == 0x00 then
		streams["dehydration_speed"] = "0"
	elseif paramsTable.dehydrationSpeed == 0x01 then
		streams["dehydration_speed"] = "400"
	elseif paramsTable.dehydrationSpeed == 0x02 then
		streams["dehydration_speed"] = "600"
	elseif paramsTable.dehydrationSpeed == 0x03 then
		streams["dehydration_speed"] = "800"
	elseif paramsTable.dehydrationSpeed == 0x04 then
		streams["dehydration_speed"] = "1000"
	elseif paramsTable.dehydrationSpeed == 0x05 then
		streams["dehydration_speed"] = "1200"
	elseif paramsTable.dehydrationSpeed == 0x06 then
		streams["dehydration_speed"] = "1400"
	elseif paramsTable.dehydrationSpeed == 0x07 then
		streams["dehydration_speed"] = "1600"
	elseif paramsTable.dehydrationSpeed == 0x08 then
		streams["dehydration_speed"] = "1300"
	end
	streams["detergent"] = tostring(paramsTable.detergent)
	streams["softener"] = tostring(paramsTable.softener)
	streams["stains"] = tostring(paramsTable.stains)
	streams["dirty_degree"] = tostring(paramsTable.dirty_degree)
	streams["progress"] = paramsTable.progress
	if paramsTable.byte31 ~= nil then
		if bit.band(paramsTable.byte31, 0x01) == 0x01 then
			streams["ai_flag"] = "on"
		else
			streams["ai_flag"] = "off"
		end
		if bit.band(paramsTable.byte31, 0x02) == 0x02 then
			streams["water_plus"] = "on"
		else
			streams["water_plus"] = "off"
		end
		if bit.band(paramsTable.byte31, 0x04) == 0x04 then
			streams["remote_control_flag"] = "1"
		else
			streams["remote_control_flag"] = "0"
		end
		if bit.band(paramsTable.byte31, 0x08) == 0x08 then
			streams["silent"] = "1"
		else
			streams["silent"] = "0"
		end
		if bit.band(paramsTable.byte31, 0x10) == 0x10 then
			streams["detergent_lack"] = "on"
		else
			streams["detergent_lack"] = "off"
		end
		if bit.band(paramsTable.byte31, 0x20) == 0x20 then
			streams["softener_lack"] = "on"
		else
			streams["softener_lack"] = "off"
		end
		if bit.band(paramsTable.byte31, 0x40) == 0x40 then
			streams["door_opened"] = "on"
		else
			streams["door_opened"] = "off"
		end
		if bit.band(paramsTable.byte31, 0x80) == 0x80 then
			streams["cycle_memory"] = "on"
		else
			streams["cycle_memory"] = "off"
		end
	end
	if bit.band(paramsTable.byte29, 0x01) == 0x01 then
		streams["soak"] = "on"
	else
		streams["soak"] = "off"
	end
	if bit.band(paramsTable.byte29, 0x04) == 0x04 then
		streams["add_rinse"] = "1"
	else
		streams["add_rinse"] = "0"
	end
	if bit.band(paramsTable.byte29, 0x08) == 0x08 then
		streams["ultraviolet_lamp"] = "1"
	else
		streams["ultraviolet_lamp"] = "0"
	end
	if bit.band(paramsTable.byte29, 0x10) == 0x10 then
		streams["eye_wash"] = "1"
	else
		streams["eye_wash"] = "0"
	end
	if bit.band(paramsTable.byte29, 0x20) == 0x20 then
		streams["microbubble"] = "1"
	else
		streams["microbubble"] = "0"
	end
	if bit.band(paramsTable.byte29, 0x40) == 0x40 then
		streams["wind_dispel"] = "1"
	else
		streams["wind_dispel"] = "0"
	end
	if bit.band(paramsTable.byte13, 0x01) == 0x01 then
		streams["memory"] = "on"
	else
		streams["memory"] = "off"
	end
	if bit.band(paramsTable.byte13, 0x02) == 0x02 then
		streams["appointment"] = "on"
	else
		streams["appointment"] = "off"
	end
	if bit.band(paramsTable.byte13, 0x04) == 0x04 then
		streams["spray_wash"] = "on"
	else
		streams["spray_wash"] = "off"
	end
	if bit.band(paramsTable.byte13, 0x08) == 0x08 then
		streams["speedy"] = "on"
		streams["old_speedy"] = "on"
	else
		streams["speedy"] = "off"
		streams["old_speedy"] = "off"
	end
	if bit.band(paramsTable.byte13, 0x10) == 0x10 then
		streams["nightly"] = "on"
	else
		streams["nightly"] = "off"
	end
	if bit.band(paramsTable.byte13, 0x20) == 0x20 then
		streams["lock"] = "on"
	else
		streams["lock"] = "off"
	end
	if bit.band(paramsTable.byte13, 0x40) == 0x40 then
		streams["down_light"] = "on"
	else
		streams["down_light"] = "off"
	end
	if bit.band(paramsTable.byte13, 0x80) == 0x80 then
		streams["easy_ironing"] = "on"
	else
		streams["easy_ironing"] = "off"
	end
	streams["appointment_time"] = tonumber(
		string.format("%02x", paramsTable.appointment_time_high_byte)
			.. string.format("%02x", paramsTable.appointment_time_low_byte),
		16
	)
	if bit.band(paramsTable.byte16, 0x01) == 0x01 then
		streams["beforehand_wash"] = "on"
	else
		streams["beforehand_wash"] = "off"
	end
	if bit.band(paramsTable.byte16, 0x02) == 0x02 then
		streams["super_clean_wash"] = "on"
	else
		streams["super_clean_wash"] = "off"
	end
	if bit.band(paramsTable.byte16, 0x04) == 0x04 then
		streams["intelligent_wash"] = "on"
	else
		streams["intelligent_wash"] = "off"
	end
	if bit.band(paramsTable.byte16, 0x08) == 0x08 then
		streams["strong_wash"] = "on"
	else
		streams["strong_wash"] = "off"
	end
	if bit.band(paramsTable.byte16, 0x10) == 0x10 then
		streams["steam_wash"] = "on"
	else
		streams["steam_wash"] = "off"
	end
	if bit.band(paramsTable.byte16, 0x20) == 0x20 then
		streams["fast_clean_wash"] = "on"
	else
		streams["fast_clean_wash"] = "off"
	end
	if bit.band(paramsTable.byte16, 0x40) == 0x40 then
		streams["disinfectant"] = "1"
	else
		streams["disinfectant"] = "0"
	end
	if bit.band(paramsTable.byte16, 0x80) == 0x80 then
		streams["active_oxygen"] = "1"
	else
		streams["active_oxygen"] = "0"
	end
	if bit.band(paramsTable.byte55, 0x01) == 0x01 then
		streams["keep_link_status"] = "on"
	else
		streams["keep_link_status"] = "off"
	end
	if bit.band(paramsTable.byte55, 0x02) == 0x02 then
		streams["flocks_switcher"] = "on"
	else
		streams["flocks_switcher"] = "off"
	end
	if bit.band(paramsTable.byte55, 0x08) == 0x08 then
		streams["drying_tunnel_overheating"] = "on"
	else
		streams["drying_tunnel_overheating"] = "off"
	end
	if bit.band(paramsTable.byte55, 0x10) == 0x10 then
		streams["bucket_water_overheating"] = "on"
	else
		streams["bucket_water_overheating"] = "off"
	end
	if bit.band(paramsTable.byte55, 0x20) == 0x20 then
		streams["fresh_anion_switch"] = "on"
	else
		streams["fresh_anion_switch"] = "off"
	end
	if bit.band(paramsTable.byte55, 0x40) == 0x40 then
		streams["keep_fresh_status"] = "on"
	else
		streams["keep_fresh_status"] = "off"
	end
	if bit.band(paramsTable.byte55, 0x80) == 0x80 then
		streams["dry_Weighing_already"] = "off"
	else
		streams["dry_Weighing_already"] = "on"
	end
	streams["project_no"] =
		tonumber(string.format("%02x", paramsTable.byte22) .. string.format("%02x", paramsTable.byte21), 16)
	streams["device_software_version"] = paramsTable.device_software_version
	streams["remain_time"] = paramsTable.remainTime
	streams["error_code"] = paramsTable.errorCode
	streams["expert_step"] = paramsTable.expertStep
	return streams
end
local function makeSum(tmpbuf, start_pos, end_pos)
	local resVal = 0
	for si = start_pos, end_pos do
		resVal = resVal + tmpbuf[si]
	end
	resVal = bit.bnot(resVal) + 1
	resVal = bit.band(resVal, 0x00ff)
	return resVal
end
local function ifControlHasByte16Params(luaTable)
	local hasByte16Params = 0
	if luaTable["beforehand_wash"] == "on" or luaTable["beforehand_wash"] == "off" then
		hasByte16Params = 1
	elseif luaTable["super_clean_wash"] == "on" or luaTable["super_clean_wash"] == "off" then
		hasByte16Params = 1
	elseif luaTable["intelligent_wash"] == "on" or luaTable["intelligent_wash"] == "off" then
		hasByte16Params = 1
	elseif luaTable["strong_wash"] == "on" or luaTable["strong_wash"] == "off" then
		hasByte16Params = 1
	elseif luaTable["steam_wash"] == "on" or luaTable["steam_wash"] == "off" then
		hasByte16Params = 1
	elseif luaTable["fast_clean_wash"] == "on" or luaTable["fast_clean_wash"] == "off" then
		hasByte16Params = 1
	elseif luaTable["soak"] == "on" or luaTable["soak"] == "off" then
		hasByte16Params = 1
	else
		hasByte16Params = 0
	end
	return hasByte16Params
end
local function extractBodyBytes(byteData)
	local msgLength = #byteData
	local msgBytes = {}
	local bodyBytes = {}
	for i = 1, msgLength do
		msgBytes[i - 1] = byteData[i]
	end
	local bodyLength = msgLength - BYTE_PROTOCOL_LENGTH - 1
	for i = 0, bodyLength - 1 do
		bodyBytes[i] = msgBytes[i + BYTE_PROTOCOL_LENGTH]
	end
	return bodyBytes
end
local function assembleUart(bodyBytes, type)
	local bodyLength = #bodyBytes + 1
	local msgLength = (bodyLength + BYTE_PROTOCOL_LENGTH + 1)
	local msgBytes = {}
	for i = 0, msgLength - 1 do
		msgBytes[i] = 0
	end
	msgBytes[0] = BYTE_PROTOCOL_HEAD
	msgBytes[1] = msgLength - 1
	msgBytes[2] = BYTE_DEVICE_TYPE
	msgBytes[9] = type
	for i = 0, bodyLength - 1 do
		msgBytes[i + BYTE_PROTOCOL_LENGTH] = bodyBytes[i]
	end
	msgBytes[msgLength - 1] = makeSum(msgBytes, 1, msgLength - 2)
	return msgBytes
end
local function decodeJsonToTable(cmd)
	local tb
	if JSON == nil then
		JSON = require("cjson")
	end
	tb = JSON.decode(cmd)
	return tb
end
local function encodeTableToJson(luaTable)
	local jsonStr
	if JSON == nil then
		JSON = require("cjson")
	end
	jsonStr = JSON.encode(luaTable)
	return jsonStr
end
local function string2table(hexstr)
	local tb = {}
	local i = 1
	local j = 1
	for i = 1, #hexstr - 1, 2 do
		local doublebytestr = string.sub(hexstr, i, i + 1)
		tb[j] = tonumber(doublebytestr, 16)
		j = j + 1
	end
	return tb
end
local function string2hexstring(str)
	local ret = ""
	for i = 1, #str do
		ret = ret .. string.format("%02x", str:byte(i))
	end
	return ret
end
local function table2string(cmd)
	local ret = ""
	local i
	for i = 1, #cmd do
		ret = ret .. string.char(cmd[i])
	end
	return ret
end
local function bitBor(num1, num2)
	return bit.bor(num1, num2)
end
local function judge_if_protocol_02ca_control(tab)
	for k in pairs(tab) do
		if protocol_02ca_control[k] ~= nil then
			return true
		end
	end
	return nil
end
local function hextonumber(hexstr)
	return tonumber(hexstr, 16)
end
local function tlv02dbCheckSum(controlTable)
	local checksum = 0
	for i = 2, #controlTable do
		checksum = checksum + controlTable[i]
	end
	return bit.band((bit.bnot(checksum) + 1), 0x00FF)
end
local function updateArg(tempTable, argsTable, controlMapping)
	for k in pairs(argsTable) do
		if controlMapping[k] then
			tempTable[k] = argsTable[k]
		end
	end
end
local function tlv02JsonToTable(type, control, controlMapping)
	local header = {
		[1] = 0xAA,
		[2] = 0xFF,
		[3] = 0xDB,
		[4] = 0x00,
		[5] = 0x00,
		[6] = 0x00,
		[7] = 0x00,
		[8] = 0x00,
		[9] = 0x00,
		[10] = 0x02,
		[11] = type,
	}
	local offset = 12
	local controlLength = 0
	for k in pairs(control) do
		header[offset] = controlMapping[k]["type"]
		controlLength = controlMapping[k]["length"]
		header[offset + 1] = controlMapping[k]["length"]
		if header[offset + 1] == 1 then
			if controlMapping[k]["value"] then
				header[offset + 2] = controlMapping[k]["value"][control[k]]
			else
				header[offset + 2] = control[k]
			end
		elseif header[offset + 1] == 2 then
			header[offset + 2] = bit.band(control[k], 0x00FF)
			header[offset + 3] = bit.rshift(bit.band(control[k], 0xFF00), 8)
		elseif header[offset + 1] == -1 then
			header[offset + 1] = #control[k]
			controlLength = #control[k]
			for j in pairs(control[k]) do
				header[offset + 1 + j] = control[k][j]
			end
		end
		offset = offset + 1 + controlLength + 1
	end
	header[2] = #header
	header[#header + 1] = tlv02dbCheckSum(header)
	return header
end
local function tlv03dbHexStrToTable(hexstr, reportMapping, reportType)
	local tb = {}
	local i = 23
	while i <= #hexstr - 2 do
		local dataType = hextonumber(string.sub(hexstr, i, i + 1))
		local length = hextonumber(string.sub(hexstr, i + 2, i + 3))
		if reportMapping[dataType] and reportMapping[dataType]["valueType"] == "list" then
			local valueList = {}
			local j = 1
			local listIndex = 1
			while j <= length * 2 do
				valueList[listIndex] = hextonumber(string.sub(hexstr, i + 3 + j, i + 4 + j))
				j = j + 2
				listIndex = listIndex + 1
			end
			tb[reportMapping[dataType]["name"]] = valueList
		elseif length == 1 then
			if reportMapping[dataType] then
				local value = hextonumber(string.sub(hexstr, i + 4, i + 5))
				if reportMapping[dataType]["value"] then
					tb[reportMapping[dataType]["name"]] = reportMapping[dataType]["value"][value]
				else
					if reportMapping[dataType]["name"] == "error_code" then
						tb[reportMapping[dataType]["name"]] = string.format("%x", value)
					else
						tb[reportMapping[dataType]["name"]] = value
					end
				end
			end
		elseif length == 2 then
			if reportMapping[dataType] then
				local value = hextonumber(string.sub(hexstr, i + 6, i + 7) .. string.sub(hexstr, i + 4, i + 5))
				if reportMapping[dataType]["value"] then
					tb[reportMapping[dataType]["name"]] = reportMapping[dataType]["value"][value]
				else
					tb[reportMapping[dataType]["name"]] = value
				end
			end
		elseif length == 3 then
			if reportMapping[dataType] then
				local value
				if
					reportMapping[dataType]["name"] == "water_consumption"
					or reportMapping[dataType]["name"] == "power_consumption"
				then
					value = hextonumber(
						string.sub(hexstr, i + 8, i + 9)
							.. string.sub(hexstr, i + 6, i + 7)
							.. string.sub(hexstr, i + 4, i + 5)
					)
				elseif reportMapping[dataType]["name"] == "appointment_end_time" then
					local todayOrTomorrow = hextonumber(string.sub(hexstr, i + 8, i + 9))
					value = hextonumber(string.sub(hexstr, i + 6, i + 7) .. string.sub(hexstr, i + 4, i + 5))
					if todayOrTomorrow == 1 then
						value = value + 1440
					end
				else
					value = hextonumber(string.sub(hexstr, i + 6, i + 7) .. string.sub(hexstr, i + 4, i + 5))
				end
				tb[reportMapping[dataType]["name"]] = value
			end
		end
		i = i + 4 + length * 2
	end
	tb["version"] = version
	tb["data_type"] = reportType
	local result = {}
	result["status"] = tb
	return encodeTableToJson(result)
end
function jsonToData(jsonCmdStr)
	if #jsonCmdStr == 0 then
		return nil
	end
	paramsInit()
	local msgBytes = {}
	local json = decodeJsonToTable(jsonCmdStr)
	paramsTable.deviceSubType = json["deviceinfo"]["deviceSubType"]
	if paramsTable.deviceSubType == 1 then
	end
	local query = json["query"]
	local control = json["control"]
	local status = json["status"]
	if control then
		if control["protocol"] and control["protocol"] == "02db" then
			local tab = {}
			updateArg(tab, control, tlv02dbControlMapping)
			msgBytes = tlv02JsonToTable(0xDB, tab, tlv02dbControlMapping)
			local ret = table2string(msgBytes)
			ret = string2hexstring(ret)
			return ret
		elseif control["protocol"] and control["protocol"] == "02dd" then
			local tab = {}
			updateArg(tab, control, tlv02ddControlMapping)
			msgBytes = tlv02JsonToTable(0xDD, tab, tlv02ddControlMapping)
			local ret = table2string(msgBytes)
			ret = string2hexstring(ret)
			return ret
		elseif judge_if_protocol_02ca_control(control) ~= nil then
			local bodyBytes = {}
			bodyBytes[0] = 0xca
			local offset = 1
			local controlLength = 0
			for k in pairs(control) do
				if protocol_02ca_control[k] ~= nil then
					bodyBytes[offset] = protocol_02ca_control[k]["type"]
					if protocol_02ca_control[k]["length"] == -1 then
						controlLength = #control[k]
						bodyBytes[offset + 1] = controlLength
						for j in pairs(control[k]) do
							bodyBytes[offset + 1 + j] = control[k][j]
						end
					else
						controlLength = protocol_02ca_control[k]["length"]
						bodyBytes[offset + 1] = controlLength
						bodyBytes[offset + 2] = control[k]
					end
					offset = offset + controlLength + 2
				end
			end
			msgBytes = assembleUart(bodyBytes, BYTE_CONTROL_REQUEST)
		else
			if status then
				updateGlobalPropertyValueByJson(status)
			end
			if control then
				updateGlobalPropertyValueByJson(control)
			end
			local bodyLength = 22
			local bodyBytes = {}
			if paramsTable.protocol_v == 2 then
				bodyLength = 54
			end
			for i = 0, bodyLength - 1 do
				bodyBytes[i] = 0xFF
			end
			bodyBytes[0] = BYTE_CONTROL_REQUEST
			if control["power"] ~= nil then
				bodyBytes[1] = paramsTable.power
			else
				if control["control_status"] ~= nil then
					bodyBytes[2] = paramsTable.controlWorkStatus
				end
				bodyBytes[4] = paramsTable.program
				bodyBytes[5] = paramsTable.waterLevel
				bodyBytes[6] = bit.band(paramsTable.soakCount, paramsTable.dryer)
				bodyBytes[7] = paramsTable.temperature
				bodyBytes[8] = paramsTable.dehydrationSpeed
				bodyBytes[9] = paramsTable.washTime
				bodyBytes[10] = paramsTable.dehydrationMin
				bodyBytes[11] = paramsTable.detergent
				bodyBytes[12] = paramsTable.softener
				bodyBytes[13] = bitBor(
					bitBor(
						bitBor(paramsTable.memory, bit.lshift(paramsTable.appointment, 1)),
						bitBor(bit.lshift(paramsTable.spray_wash, 2), bit.lshift(paramsTable.old_speedy, 3))
					),
					bitBor(
						bitBor(bit.lshift(paramsTable.lock, 5), bit.lshift(paramsTable.nightly, 4)),
						bitBor(bit.lshift(paramsTable.down_light, 6), bit.lshift(paramsTable.easy_ironing, 7))
					)
				)
				bodyBytes[14] = paramsTable.appointment_time_low_byte
				bodyBytes[15] = paramsTable.appointment_time_high_byte
				if ifControlHasByte16Params(control) == 0 then
					bodyBytes[16] = 0xFF
				else
					bodyBytes[16] = bitBor(
						bitBor(
							bitBor(paramsTable.beforehand_wash, bit.lshift(paramsTable.super_clean_wash, 1)),
							bitBor(bit.lshift(paramsTable.intelligent_wash, 2), bit.lshift(paramsTable.strong_wash, 3))
						),
						bitBor(
							bitBor(bit.lshift(paramsTable.steam_wash, 4), bit.lshift(paramsTable.fast_clean_wash, 5)),
							bit.lshift(paramsTable.soak, 6)
						)
					)
				end
				bodyBytes[17] = paramsTable.stains
				bodyBytes[18] = bitBor(
					bitBor(paramsTable.add_rinse, bit.lshift(paramsTable.ultraviolet_lamp, 2)),
					bitBor(bit.lshift(paramsTable.eye_wash, 4), bit.lshift(paramsTable.microbubble, 6))
				)
				bodyBytes[19] = bitBor(
					bitBor(paramsTable.wind_dispel, bit.lshift(paramsTable.speedy, 2)),
					bitBor(bit.lshift(paramsTable.water_plus, 4), bit.lshift(paramsTable.silent, 6))
				)
				bodyBytes[20] = paramsTable.dirty_degree
				bodyBytes[21] = bitBor(
					bitBor(paramsTable.active_oxygen, bit.lshift(paramsTable.ai, 2)),
					bit.lshift(paramsTable.disinfectant, 4)
				)
				if paramsTable.protocol_v == 2 then
					bodyBytes[22] = 2
					if protocolV2Table["season"] ~= nil then
						bodyBytes[23] = protocolV2Table["season"]
					else
						bodyBytes[23] = 0xFF
					end
					bodyBytes[24] = bitBor(
						bitBor(
							protocolV2Table["cycle_memory"],
							bit.lshift(protocolV2Table["clear_flocks_wash_count"], 2)
						),
						bitBor(
							bit.lshift(protocolV2Table["flocks_switcher"], 4),
							bit.lshift(protocolV2Table["fresh_anion_switch"], 6)
						)
					)
					if protocolV2Table["keep_link"] ~= nil then
						bodyBytes[25] = protocolV2Table["keep_link"]
					else
						bodyBytes[25] = 0xFF
					end
					if protocolV2Table["fresh_air_time"] ~= nil then
						bodyBytes[26] = protocolV2Table["fresh_air_time"]
					else
						bodyBytes[26] = 0xFF
					end
					if protocolV2Table["flocks_remind_period"] ~= nil then
						bodyBytes[27] = protocolV2Table["flocks_remind_period"]
					else
						bodyBytes[27] = 0xFF
					end
					if cloud_cycle["cloud_cycle_low"] ~= nil then
						bodyBytes[36] = cloud_cycle["cloud_cycle_low"]
					else
						bodyBytes[36] = 0xFF
					end
					if cloud_cycle["cloud_cycle_high"] ~= nil then
						bodyBytes[37] = cloud_cycle["cloud_cycle_high"]
					else
						bodyBytes[37] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai1"] ~= nil then
						bodyBytes[38] = cloud_cycle["cloud_cycle_jiepai1"]
					else
						bodyBytes[38] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai2"] ~= nil then
						bodyBytes[39] = cloud_cycle["cloud_cycle_jiepai2"]
					else
						bodyBytes[39] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai3"] ~= nil then
						bodyBytes[40] = cloud_cycle["cloud_cycle_jiepai3"]
					else
						bodyBytes[40] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai4"] ~= nil then
						bodyBytes[41] = cloud_cycle["cloud_cycle_jiepai4"]
					else
						bodyBytes[41] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai_time1"] ~= nil then
						bodyBytes[42] = cloud_cycle["cloud_cycle_jiepai_time1"]
					else
						bodyBytes[42] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai_time2"] ~= nil then
						bodyBytes[43] = cloud_cycle["cloud_cycle_jiepai_time2"]
					else
						bodyBytes[43] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai_time3"] ~= nil then
						bodyBytes[44] = cloud_cycle["cloud_cycle_jiepai_time3"]
					else
						bodyBytes[44] = 0xFF
					end
					if cloud_cycle["cloud_cycle_jiepai_time4"] ~= nil then
						bodyBytes[45] = cloud_cycle["cloud_cycle_jiepai_time4"]
					else
						bodyBytes[45] = 0xFF
					end
					if cloud_cycle["customize_machine_cycle"] ~= nil then
						bodyBytes[46] = cloud_cycle["customize_machine_cycle"]
					else
						bodyBytes[46] = 0xFF
					end
					if protocolV2Table["detergent_density"] ~= nil then
						bodyBytes[47] = protocolV2Table["detergent_density"]
					else
						bodyBytes[47] = 0xFF
					end
					if protocolV2Table["softener_density"] ~= nil then
						bodyBytes[48] = protocolV2Table["softener_density"]
					else
						bodyBytes[48] = 0xFF
					end
					if protocolV2Table["detergent_global"] ~= nil then
						bodyBytes[49] = protocolV2Table["detergent_global"]
					else
						bodyBytes[49] = 0xFF
					end
					if protocolV2Table["softener_global"] ~= nil then
						bodyBytes[50] = protocolV2Table["softener_global"]
					else
						bodyBytes[50] = 0xFF
					end
					if protocolV2Table["detergent_density_global"] ~= nil then
						bodyBytes[51] = protocolV2Table["detergent_density_global"]
					else
						bodyBytes[51] = 0xFF
					end
					if protocolV2Table["softener_density_global"] ~= nil then
						bodyBytes[52] = protocolV2Table["softener_density_global"]
					else
						bodyBytes[52] = 0xFF
					end
				end
				if control["control_status"] == "pause" then
					bodyBytes[4] = 0xff
				end
				if control["merge"] == "false" then
					bodyBytes[13] = 0xff
					bodyBytes[16] = 0xff
				end
			end
			msgBytes = assembleUart(bodyBytes, BYTE_CONTROL_REQUEST)
		end
	elseif query then
		local bodyBytes = {}
		if query["protocol"] and query["protocol"] == "03db" then
			msgBytes = tlv03dbQueryTable
			local hex = ""
			for key = 1, #msgBytes, 1 do
				hex = hex .. string.format("%02x", msgBytes[key])
			end
			return hex
		elseif query["protocol"] and query["protocol"] == "03ca" then
			bodyBytes[0] = 0xca
			local offset = 1
			for k in pairs(query) do
				if k ~= "protocol" and protocol_02ca_control[k] ~= nil then
					bodyBytes[offset] = protocol_02ca_control[k]["type"]
					bodyBytes[offset + 1] = 0x00
					offset = offset + 2
				end
			end
			msgBytes = assembleUart(bodyBytes, BYTE_QUERY_REQUEST)
		else
			bodyBytes[0] = 0x03
			msgBytes = assembleUart(bodyBytes, BYTE_QUERY_REQUEST)
		end
	end
	local infoM = {}
	local length = #msgBytes + 1
	for i = 1, length do
		infoM[i] = msgBytes[i - 1]
	end
	local ret = table2string(infoM)
	ret = string2hexstring(ret)
	return ret
end
function dataToJson(jsonStr)
	if not jsonStr then
		return nil
	end
	paramsInit()
	local json = decodeJsonToTable(jsonStr)
	local deviceinfo = json["deviceinfo"]
	paramsTable.deviceSubType = deviceinfo["deviceSubType"]
	if paramsTable.deviceSubType == 1 then
	end
	binData = string.lower(json["msg"]["data"])
	local status = json["status"]
	local bodyBytes = {}
	local byteData = string2table(binData)
	dataType = string.sub(binData, 19, 22)
	bodyBytes = extractBodyBytes(byteData)
	local ret = updateGlobalPropertyValueByByte(bodyBytes)
	local retTable = {}
	if dataType == "02db" or dataType == "03db" or dataType == "04db" then
		return tlv03dbHexStrToTable(binData, tlv03dbReportMapping, dataType)
	elseif dataType == "04ca" or dataType == "03ca" or dataType == "02ca" then
		local temTable = {}
		temTable["version"] = VALUE_VERSION
		temTable["data_type"] = dataType
		temTable["ca_voice_volume"] = caMap["ca_voice_volume"]
		temTable["ca_voice_type"] = caMap["ca_voice_type"]
		temTable["ca_cycle_recommend"] = caMap["ca_cycle_recommend"]
		temTable["ca_voice_not_disturb_switch"] = caMap["ca_voice_not_disturb_switch"]
		temTable["ca_keep_fresh_follow_up_cycle"] = caMap["ca_keep_fresh_follow_up_cycle"]
		temTable["ca_voice_colour"] = caMap["ca_voice_colour"]
		temTable["ca_auto_door_switch"] = caMap["ca_auto_door_switch"]
		temTable["ca_voice_not_disturb_start"] = caMap["ca_voice_not_disturb_start"]
		temTable["ca_voice_not_disturb_end"] = caMap["ca_voice_not_disturb_end"]
		temTable["ca_dirty_level"] = caMap["ca_dirty_level"]
		temTable["ca_care_level"] = caMap["ca_care_level"]
		temTable["ca_cloud_program_status"] = caMap["ca_cloud_program_status"]
		temTable["ca_infrared_door"] = caMap["ca_infrared_door"]
		temTable["ca_cvv"] = caMap["ca_cvv"]
		temTable["ca_cycle_sort_memory"] = caMap["ca_cycle_sort_memory"]
		temTable["ca_cycle_sync"] = caMap["ca_cycle_sync"]
		temTable["ca_refreshing"] = caMap["ca_refreshing"]
		temTable["ca_wash_dry_link"] = caMap["ca_wash_dry_link"]
		temTable["ca_detergent_lack_threshold"] = caMap["ca_detergent_lack_threshold"]
		temTable["ca_softener_lack_threshold"] = caMap["ca_softener_lack_threshold"]
		temTable["ca_smart_line"] = caMap["ca_smart_line"]
		temTable["ca_tube_clean_time"] = caMap["ca_tube_clean_time"]
		temTable["ca_default_anion_switch"] = caMap["ca_default_anion_switch"]
		temTable["ca_location_code"] = caMap["ca_location_code"]
		temTable["running_prpgress_detail"] = caMap["running_prpgress_detail"]
		temTable["ca_detergent_lack"] = caMap["ca_detergent_lack"]
		temTable["ca_softner_lack"] = caMap["ca_softner_lack"]
		retTable["status"] = temTable
	elseif dataType == "0405" then
		local temTable = {}
		temTable["version"] = VALUE_VERSION
		temTable["data_type"] = dataType
		temTable["power_consumption"] = paramsTable.power_consumption
		temTable["water_consumption"] = paramsTable.water_consumption
		temTable["clean_notification"] = paramsTable.clean_notification
		temTable["fresh_air"] = paramsTable.fresh_air
		retTable["status"] = temTable
	elseif dataType == "0404" or dataType == "0303" or dataType == "0202" then
		retTable["status"] = assembleJsonByGlobalProperty()
		retTable["status"]["data_type"] = dataType
	else
		local temTable = {}
		temTable["version"] = VALUE_VERSION
		temTable["data_type"] = dataType
		retTable["status"] = temTable
	end
	local ret = encodeTableToJson(retTable)
	return ret
end
