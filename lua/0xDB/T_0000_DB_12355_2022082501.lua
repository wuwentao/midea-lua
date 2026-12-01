local bit = require("bit")
----滚筒洗衣机协议解析
----author: tody.yang
----email ：jun6.yang@midea.com
----date  : 2019/10/12
local JSON = require("cjson")

-----------------JSON相关key值变量-----------------
-- 版本号
local KEY_RUNNING_WORK_STATUS = "running_status"

----------------JSON相关value值变量----------------
-- 版本号
local VALUE_VERSION = 44

-----------------二进制相关属性变量----------------
-- 设备
local BYTE_DEVICE_TYPE = 0xDB
-- 消息类型
local BYTE_CONTROL_REQUEST = 0x02
local BYTE_QUERY_REQUEST = 0x03
-- 协议头及长度
local BYTE_PROTOCOL_HEAD = 0xAA
local BYTE_PROTOCOL_LENGTH = 0x0A
-- 电源
local BYTE_POWER_ON = 0x01
local BYTE_POWER_OFF = 0x00
-- 控制状态
local BYTE_CONTROL_WORK_STATUS_START = 0x01
local BYTE_CONTROL_WORK_STATUS_PAUSE = 0x00
-- 运行状态
local BYTE_RUNNING_WORK_STATUS_IDLE = 0x00
local BYTE_RUNNING_WORK_STATUS_STANDBY = 0x01
local BYTE_RUNNING_WORK_STATUS_START = 0x02
local BYTE_RUNNING_WORK_STATUS_PAUSE = 0x03
local BYTE_RUNNING_WORK_STATUS_END = 0x04
local BYTE_RUNNING_WORK_STATUS_FAULT = 0x05
local BYTE_RUNNING_WORK_STATUS_DELAY = 0x06
-- 模式
local BYTE_MODE_NORMAL = 0x00
local BYTE_MODE_FACTORY_TEST = 0x01
local BYTE_MODE_SERVICE = 0x02
local BYTE_MODE_NORMAL_CONTINUS = 0x03

-------------------定义属性变量--------------------
-- local power  = 0
-- local controlWorkStatus = 0
-- local runningWorkStatus = 0
-- local mode = 0
-- local program = 0
-- local waterLevel =0
-- local dryer = 0
-- local soakCount = 0
-- local temperature =0
-- local washTime = 0
-- local dehydrationMin = 0
-- local dehydrationSpeed = 0
-- local detergent = 0
-- local softener = 0
-- local progress = 0
-- local memory = 0
-- local appointment = 0
-- local spray_wash = 0
-- local old_speedy = 0
-- local nightly = 0
-- local lock = 0
-- local down_light = 0
-- local easy_ironing = 0
-- local beforehand_wash = 0
-- local super_clean_wash = 0
-- local intelligent_wash = 0
-- local strong_wash = 0
-- local steam_wash = 0
-- local fast_clean_wash = 0
-- local soak = 0
-- local appointment_time_low_byte = 0
-- local appointment_time_high_byte = 0
-- local remainTime = 0
-- local errorCode = 0
-- local wash_time_value = 0
-- local dehydration_time_value = 0
-- local stains = 0
-- local dirty_degree = 0
-- local add_rinse = 0
-- local ultraviolet_lamp = 0
-- local eye_wash = 0
-- local microbubble = 0
-- local wind_dispel = 0
-- local speedy = 0
-- local water_plus = 0
-- local silent = 0
-- local byte13
-- local byte21
-- local byte22
-- local byte25
-- local byte29
-- local byte31
-- local favorite_memory
-- local active_oxygen = 0
-- local ai = 0
-- local disinfectant = 0
-- local deviceSubType = "0"
-- local expertStep = 0
-- local ca_dirty_level
-- local ca_care_level
-- local ca_cloud_program_status
-- local ca_cvv
-- local ca_infrared_door

local protocol_02ca_control = {
	["ca_dirty_level"] = {
		["type"] = 0xd2,
		["length"] = 1,
	},
	["ca_care_level"] = {
		["type"] = 0xd3,
		["length"] = 1,
	},
	["ca_infrared_door"] = {
		["type"] = 0xde,
		["length"] = 1,
	},
}

-- local water_consumption
-- local power_consumption
-- local clean_notification
-- local fresh_air

-- local keep_link = 0
-- local keep_link_status = 0
-- local byte55
-- local fresh_air_time = 0

local paramsTable = {}
-- 解决缓存问题，指令转换前重置变量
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
	paramsTable.speedy = 0
	paramsTable.water_plus = 0
	paramsTable.silent = 0
	paramsTable.byte13 = 0
	paramsTable.byte21 = 0
	paramsTable.byte22 = 0
	paramsTable.byte25 = 0
	paramsTable.byte29 = 0
	paramsTable.byte31 = 0
	paramsTable.favorite_memory = 0
	paramsTable.active_oxygen = 0
	paramsTable.ai = 0
	paramsTable.disinfectant = 0
	paramsTable.deviceSubType = "0"
	paramsTable.expertStep = 0
	paramsTable.ca_dirty_level = 0
	paramsTable.ca_care_level = 0
	paramsTable.ca_cloud_program_status = 0
	paramsTable.ca_cvv = 0
	paramsTable.ca_infrared_door = 0
	paramsTable.water_consumption = 0
	paramsTable.power_consumption = 0
	paramsTable.clean_notification = 0
	paramsTable.fresh_air = 0
	paramsTable.keep_link = 0
	paramsTable.keep_link_status = 0
	paramsTable.byte55 = 0
	paramsTable.fresh_air_time = 0
	paramsTable.device_software_version = 0
end
-----------根据电控协议不同，需要改变的函数-------------
-- 根据 json 修改属性变量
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
		-- 滚筒洗衣机MG90V150WD型号特殊处理 ，如果是婴儿服，则组装童装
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
	elseif luaTable["program"] == "eco_40_60" then
		paramsTable.program = 0x6C
	elseif luaTable["program"] == "steam_care" then
		paramsTable.program = 0x6D
	elseif luaTable["program"] == "allergy_care" then
		paramsTable.program = 0x6E
	elseif luaTable["program"] == "greatwaves" then
		paramsTable.program = 0x6F
	elseif luaTable["program"] == "wash45" then
		paramsTable.program = 0x71
	elseif luaTable["program"] == "quick12" then
		paramsTable.program = 0x72
	elseif luaTable["program"] == "bulky" then
		paramsTable.program = 0x73
	elseif luaTable["program"] == "whites" then
		paramsTable.program = 0x74
	elseif luaTable["program"] == "towels" then
		paramsTable.program = 0x75
	elseif luaTable["program"] == "delicates" then
		paramsTable.program = 0x76
	elseif luaTable["program"] == "drum_clean" then
		paramsTable.program = 0x77
	elseif luaTable["program"] == "casual" then
		paramsTable.program = 0x79
	elseif luaTable["program"] == "quick20" then
		paramsTable.program = 0x7a
	elseif luaTable["program"] == "wash_and_dry" then
		paramsTable.program = 0x80
	elseif luaTable["program"] == "auto_dry" then
		paramsTable.program = 0x81
	elseif luaTable["program"] == "time_dry" then
		paramsTable.program = 0x82
	elseif luaTable["program"] == "forget_no_worry" then
		paramsTable.program = 0x90
	elseif luaTable["program"] == "dark" then
		paramsTable.program = 0x94
	elseif luaTable["program"] == "shoes" then
		paramsTable.program = 0x95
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

	if luaTable["speedy"] == "off" then
		paramsTable.speedy = 0
	elseif luaTable["speedy"] == "on" then
		paramsTable.speedy = 1
	else
		paramsTable.speedy = 3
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

	if luaTable["keep_link"] ~= nil then
		paramsTable.keep_link = luaTable["keep_link"]
	else
		paramsTable.keep_link = 0xff
	end

	if luaTable["fresh_air_time"] ~= nil then
		paramsTable.fresh_air_time = luaTable["fresh_air_time"]
	else
		paramsTable.fresh_air_time = 0xff
	end
end

-- 根据传入的json解析出的设备状态 byte[] 值修改全局变量值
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
		if messageBytes[6] ~= nil then
			paramsTable.dryer = bit.band(messageBytes[6], 0x0F)
			paramsTable.soakCount = bit.rshift(bit.band(messageBytes[6], 0xF0), 4)
		end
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
		if messageBytes[18] ~= nil then
			paramsTable.remainTime = messageBytes[17] + bit.lshift(messageBytes[18], 8)
		end
		paramsTable.byte21 = messageBytes[21]
		paramsTable.byte22 = messageBytes[22]
		paramsTable.device_software_version = messageBytes[23]
		if messageBytes[24] ~= nil then
			paramsTable.errorCode = messageBytes[24]
		end
		paramsTable.byte25 = messageBytes[25]
		paramsTable.stains = messageBytes[26]
		paramsTable.wash_time_value = messageBytes[27]
		paramsTable.dehydration_time_value = messageBytes[28]
		paramsTable.byte29 = messageBytes[29]
		paramsTable.dirty_degree = messageBytes[30]
		-- 洗衣专家模式下的当前step
		paramsTable.expertStep = messageBytes[19]
		paramsTable.byte31 = messageBytes[31]
		paramsTable.favorite_memory = messageBytes[35]
		paramsTable.keep_link = messageBytes[54]
		paramsTable.byte55 = messageBytes[55]
	elseif dataType == "04ca" or dataType == "03ca" or dataType == "02ca" then
		local ca_start_offset = 23
		while ca_start_offset <= #binData - 2 do
			local type = string.sub(binData, ca_start_offset, ca_start_offset + 1)
			local length = string.sub(binData, ca_start_offset + 2, ca_start_offset + 3) -- 长度2字节及以上，要注意转换的方式，目前统一转10进制
			local value = string.sub(binData, ca_start_offset + 4, ca_start_offset + 4 + 2 * length - 1)
			if type == "d2" then
				paramsTable.ca_dirty_level = tonumber(value, 16)
			elseif type == "d3" then
				paramsTable.ca_care_level = tonumber(value, 16)
			elseif type == "d4" then
				paramsTable.ca_cloud_program_status = tonumber(value, 16)
			elseif type == "dd" then
				paramsTable.ca_cvv = tonumber(value, 16)
			elseif type == "de" then
				paramsTable.ca_infrared_door = tonumber(value, 16)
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

-- 将属性值转换为最终 table
local function assembleJsonByGlobalProperty()
	local streams = {}
	-- 版本
	streams["version"] = VALUE_VERSION
	-- 电源
	if paramsTable.power == BYTE_POWER_ON then
		streams["power"] = "on"
	elseif paramsTable.power == BYTE_POWER_OFF then
		streams["power"] = "off"
	end
	-- 负离子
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

	-- 模式
	if paramsTable.mode == BYTE_MODE_NORMAL then
		streams["mode"] = "normal"
	elseif paramsTable.mode == BYTE_MODE_FACTORY_TEST then
		streams["mode"] = "factory_test"
	elseif paramsTable.mode == BYTE_MODE_SERVICE then
		streams["mode"] = "service"
	elseif paramsTable.mode == BYTE_MODE_NORMAL_CONTINUS then
		streams["mode"] = "normal_continus"
	end

	-- 程序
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
		-- 滚筒洗衣机MG90V150WD型号特殊处理 ，如果是童装，则组装婴儿服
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
	elseif paramsTable.program == 0x6C then
		streams["program"] = "eco_40_60"
	elseif paramsTable.program == 0x6D then
		streams["program"] = "steam_care"
	elseif paramsTable.program == 0x6E then
		streams["program"] = "allergy_care"
	elseif paramsTable.program == 0x6F then
		streams["program"] = "greatwaves"
	elseif paramsTable.program == 0x71 then
		streams["program"] = "wash45"
	elseif paramsTable.program == 0x72 then
		streams["program"] = "quick12"
	elseif paramsTable.program == 0x73 then
		streams["program"] = "bulky"
	elseif paramsTable.program == 0x74 then
		streams["program"] = "whites"
	elseif paramsTable.program == 0x75 then
		streams["program"] = "towels"
	elseif paramsTable.program == 0x76 then
		streams["program"] = "delicates"
	elseif paramsTable.program == 0x77 then
		streams["program"] = "drum_clean"
	elseif paramsTable.program == 0x79 then
		streams["program"] = "casual"
	elseif paramsTable.program == 0x7a then
		streams["program"] = "quick20"
	elseif paramsTable.program == 0x80 then
		streams["program"] = "wash_and_dry"
	elseif paramsTable.program == 0x81 then
		streams["program"] = "auto_dry"
	elseif paramsTable.program == 0x82 then
		streams["program"] = "time_dry"
	elseif paramsTable.program == 0x90 then
		streams["program"] = "forget_no_worry"
	elseif paramsTable.program == 0x94 then
		streams["program"] = "dark"
	elseif paramsTable.program == 0x95 then
		streams["program"] = "shoes"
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
	end

	streams["wash_time"] = paramsTable.washTime
	streams["dehydration_time"] = paramsTable.dehydrationMin

	streams["wash_time_value"] = paramsTable.wash_time_value
	streams["dehydration_time_value"] = paramsTable.dehydration_time_value

	-- 脱水速度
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

	if paramsTable.byte55 ~= nil then
		if bit.band(paramsTable.byte55, 0x01) == 0x01 then
			streams["keep_link_status"] = "on"
		else
			streams["keep_link_status"] = "off"
		end
	end

	if paramsTable.byte31 ~= nil then
		if bit.band(paramsTable.byte31, 0x01) == 0x01 then
			streams["ai_flag"] = "on"
		else
			streams["ai_flag"] = "off"
		end

		if bit.band(paramsTable.byte31, 0x02) == 0x02 then
			streams["water_plus"] = "1"
		else
			streams["water_plus"] = "0"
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
	end

	if paramsTable.byte29 ~= nil then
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

		if bit.band(paramsTable.byte29, 0x80) == 0x80 then
			streams["hy_pro"] = "1"
		else
			streams["hy_pro"] = "0"
		end
	end

	if paramsTable.byte13 ~= nil then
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

		if bit.band(paramsTable.byte13, 0x08) == 0x08 then -- 加速洗上报都用speedy，老机型控制指令用第13字节，新机型控制指令用第19字节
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
	end

	if paramsTable.appointment_time_high_byte ~= nil and paramsTable.appointment_time_low_byte ~= nil then
		streams["appointment_time"] = tonumber(
			string.format("%02x", paramsTable.appointment_time_high_byte)
				.. string.format("%02x", paramsTable.appointment_time_low_byte),
			16
		)
	end

	if paramsTable.byte25 ~= nil then
		if bit.band(paramsTable.byte25, 0x01) == 0x01 then
			streams["beforehand_wash"] = "on"
		else
			streams["beforehand_wash"] = "off"
		end
		if bit.band(paramsTable.byte25, 0x02) == 0x02 then
			streams["super_clean_wash"] = "on"
		else
			streams["super_clean_wash"] = "off"
		end
		if bit.band(paramsTable.byte25, 0x04) == 0x04 then
			streams["intelligent_wash"] = "on"
		else
			streams["intelligent_wash"] = "off"
		end
		if bit.band(paramsTable.byte25, 0x08) == 0x08 then
			streams["strong_wash"] = "on"
		else
			streams["strong_wash"] = "off"
		end
		if bit.band(paramsTable.byte25, 0x10) == 0x10 then
			streams["steam_wash"] = "on"
		else
			streams["steam_wash"] = "off"
		end
		if bit.band(paramsTable.byte25, 0x20) == 0x20 then
			streams["fast_clean_wash"] = "on"
		else
			streams["fast_clean_wash"] = "off"
		end
		if bit.band(paramsTable.byte25, 0x40) == 0x40 then
			streams["disinfectant"] = "1"
		else
			streams["disinfectant"] = "0"
		end
		if bit.band(paramsTable.byte25, 0x80) == 0x80 then
			streams["active_oxygen"] = "1"
		else
			streams["active_oxygen"] = "0"
		end
	end

	if paramsTable.byte21 ~= nil and paramsTable.byte22 ~= nil then
		streams["project_no"] =
			tonumber(string.format("%02x", paramsTable.byte22) .. string.format("%02x", paramsTable.byte21), 16)
	end
	streams["device_software_version"] = paramsTable.device_software_version
	streams["remain_time"] = paramsTable.remainTime
	streams["error_code"] = paramsTable.errorCode

	-- 洗衣专家模式下的当前step
	streams["expert_step"] = paramsTable.expertStep
	streams["favorite_memory"] = paramsTable.favorite_memory

	streams["keep_link"] = paramsTable.keep_link
	return streams
end

-- sum校验
local function makeSum(tmpbuf, start_pos, end_pos)
	local resVal = 0

	for si = start_pos, end_pos do
		resVal = resVal + tmpbuf[si]
	end
	resVal = bit.bnot(resVal) + 1
	resVal = bit.band(resVal, 0x00ff)
	return resVal
end

------------以下是一些公共的函数-----------
-- 从byteData中提取body message
local function extractBodyBytes(byteData)
	local msgLength = #byteData
	local msgBytes = {}
	local bodyBytes = {}
	for i = 1, msgLength do
		msgBytes[i - 1] = byteData[i]
	end

	-- 检验 sum 判断消息格式是否正确
	-- 广域网返回不正确，暂时不校验
	--    local sumRes = makeSum(msgBytes, 1, msgLength-2)
	--    if (sumRes ~= msgBytes[msgLength-1]) then
	--        return nil
	--    end

	local bodyLength = msgLength - BYTE_PROTOCOL_LENGTH - 1
	-- 获取 body 部分
	for i = 0, bodyLength - 1 do
		bodyBytes[i] = msgBytes[i + BYTE_PROTOCOL_LENGTH]
	end

	-- 检验 crc 判断消息格式是否正确
	--    local crcRes = crc8_854(bodyBytes, 0, bodyLength -2)
	--    if (crcRes ~= bodyBytes[bodyLength-1]) then
	--        return nil
	--    end

	return bodyBytes
end

-- 1.将bodyBytes 组装上Uart头部信息和尾部校验码。
-- 2.传入的 bodyBytes 为索引从0开始。
-- 3.返回的 table 索引也从0开始。
local function assembleUart(bodyBytes, type)
	local bodyLength = #bodyBytes + 1
	local msgLength = (bodyLength + BYTE_PROTOCOL_LENGTH + 1)
	local msgBytes = {}

	for i = 0, msgLength - 1 do
		msgBytes[i] = 0
	end
	-- 构造消息部分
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

-- CRC表
local crc8_854_table = {
	0,
	94,
	188,
	226,
	97,
	63,
	221,
	131,
	194,
	156,
	126,
	32,
	163,
	253,
	31,
	65,
	157,
	195,
	33,
	127,
	252,
	162,
	64,
	30,
	95,
	1,
	227,
	189,
	62,
	96,
	130,
	220,
	35,
	125,
	159,
	193,
	66,
	28,
	254,
	160,
	225,
	191,
	93,
	3,
	128,
	222,
	60,
	98,
	190,
	224,
	2,
	92,
	223,
	129,
	99,
	61,
	124,
	34,
	192,
	158,
	29,
	67,
	161,
	255,
	70,
	24,
	250,
	164,
	39,
	121,
	155,
	197,
	132,
	218,
	56,
	102,
	229,
	187,
	89,
	7,
	219,
	133,
	103,
	57,
	186,
	228,
	6,
	88,
	25,
	71,
	165,
	251,
	120,
	38,
	196,
	154,
	101,
	59,
	217,
	135,
	4,
	90,
	184,
	230,
	167,
	249,
	27,
	69,
	198,
	152,
	122,
	36,
	248,
	166,
	68,
	26,
	153,
	199,
	37,
	123,
	58,
	100,
	134,
	216,
	91,
	5,
	231,
	185,
	140,
	210,
	48,
	110,
	237,
	179,
	81,
	15,
	78,
	16,
	242,
	172,
	47,
	113,
	147,
	205,
	17,
	79,
	173,
	243,
	112,
	46,
	204,
	146,
	211,
	141,
	111,
	49,
	178,
	236,
	14,
	80,
	175,
	241,
	19,
	77,
	206,
	144,
	114,
	44,
	109,
	51,
	209,
	143,
	12,
	82,
	176,
	238,
	50,
	108,
	142,
	208,
	83,
	13,
	239,
	177,
	240,
	174,
	76,
	18,
	145,
	207,
	45,
	115,
	202,
	148,
	118,
	40,
	171,
	245,
	23,
	73,
	8,
	86,
	180,
	234,
	105,
	55,
	213,
	139,
	87,
	9,
	235,
	181,
	54,
	104,
	138,
	212,
	149,
	203,
	41,
	119,
	244,
	170,
	72,
	22,
	233,
	183,
	85,
	11,
	136,
	214,
	52,
	106,
	43,
	117,
	151,
	201,
	74,
	20,
	246,
	168,
	116,
	42,
	200,
	150,
	21,
	75,
	169,
	247,
	182,
	232,
	10,
	84,
	215,
	137,
	107,
	53,
}

-- CRC校验
local function crc8_854(dataBuf, start_pos, end_pos)
	local crc = 0

	for si = start_pos, end_pos do
		crc = crc8_854_table[bit.band(bit.bxor(crc, dataBuf[si]), 0xFF) + 1]
	end

	return crc
end

-- 将json字符串转换为 lua中的table
local function decodeJsonToTable(cmd)
	local tb

	if JSON == nil then
		JSON = require("cjson")
	end

	tb = JSON.decode(cmd)

	return tb
end

-- 将lua中的table 转换为json字符串
local function encodeTableToJson(luaTable)
	local jsonStr

	if JSON == nil then
		JSON = require("cjson")
	end

	jsonStr = JSON.encode(luaTable)

	return jsonStr
end

-- 十六进制 string 转 table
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

-- 十六进制 string 输出
local function string2hexstring(str)
	local ret = ""

	for i = 1, #str do
		ret = ret .. string.format("%02x", str:byte(i))
	end

	return ret
end

-- table 转 string
local function table2string(cmd)
	local ret = ""
	local i

	for i = 1, #cmd do
		ret = ret .. string.char(cmd[i])
	end

	return ret
end

-- 检查data的值是否超过边界
local function checkBoundary(data, min, max)
	if not data then
		data = 0
	end

	data = tonumber(data)

	if (data >= min) and (data <= max) then
		return data
	else
		if data < min then
			return min
		else
			return max
		end
	end
end

-- 打印 table 表
local function print_lua_table(lua_table, indent)
	indent = indent or 0

	for k, v in pairs(lua_table) do
		if type(k) == "string" then
			k = string.format("%q", k)
		end

		local szSuffix = ""

		if type(v) == "table" then
			szSuffix = "{"
		end

		local szPrefix = string.rep("    ", indent)
		formatting = szPrefix .. "[" .. k .. "]" .. " = " .. szSuffix

		if type(v) == "table" then
			print(formatting)

			print_lua_table(v, indent + 1)

			print(szPrefix .. "},")
		else
			local szValue = ""

			if type(v) == "string" then
				szValue = string.format("%q", v)
			else
				szValue = tostring(v)
			end

			print(formatting .. szValue .. ",")
		end
	end
end

local function bitBor(num1, num2)
	return bit.bor(num1, num2)
end

local function judge_if_protocol_02ca_control(tab)
	-- 此处需要由前端保证，不能0202和02ca的控制指令混用，混用情况下下发02ca
	for k in pairs(tab) do
		if protocol_02ca_control[k] ~= nil then
			return true
		end
	end
	return nil
end

-- json转二进制，可传入原状态
function jsonToData(jsonCmdStr)
	if #jsonCmdStr == 0 then
		return nil
	end
	paramsInit()
	local msgBytes = {}
	local json = decodeJsonToTable(jsonCmdStr)
	-- TODO 根据设备子类型来处理协议差异
	paramsTable.deviceSubType = json["deviceinfo"]["deviceSubType"]
	if paramsTable.deviceSubType == 1 then
	end

	local query = json["query"]
	local control = json["control"]
	local status = json["status"]
	-- 当前是查询指令，构造固定的二进制即可
	if control then
		if judge_if_protocol_02ca_control(control) ~= nil then
			local bodyBytes = {}
			bodyBytes[0] = 0xca
			local offset = 1
			for k in pairs(control) do
				bodyBytes[offset] = protocol_02ca_control[k]["type"]
				bodyBytes[offset + 1] = protocol_02ca_control[k]["length"]
				bodyBytes[offset + 2] = control[k]
				offset = offset + 3
			end
			msgBytes = assembleUart(bodyBytes, BYTE_CONTROL_REQUEST)
		else
			-- 将原始状态 转换为属性
			if status then
				updateGlobalPropertyValueByJson(status)
			end

			-- 将用户控制 转换为属性
			if control then
				updateGlobalPropertyValueByJson(control)
			end

			local bodyLength = 27
			local bodyBytes = {}
			for i = 0, bodyLength - 1 do
				bodyBytes[i] = 0xFF
			end
			-- 构造消息 body 部分
			bodyBytes[0] = BYTE_CONTROL_REQUEST
			-- 电源开关控制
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
				-- 筒灯和老的加速洗控制时不能同时存在，这会导致0xff是无效还是13字节功能都打开的问题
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
				bodyBytes[22] = 0xff
				bodyBytes[23] = 0xff
				bodyBytes[24] = 0xff
				bodyBytes[25] = paramsTable.keep_link
				bodyBytes[26] = paramsTable.fresh_air_time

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
		-- 构造消息 body 部分
		local bodyBytes = {}
		if query["protocol"] and query["protocol"] == "03ca" then
			bodyBytes[0] = 0xca
			local offset = 1
			for k in pairs(query) do
				if k ~= "protocol" then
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
	-- lua table 索引从 1 开始，因此此处要重新转换一次
	local infoM = {}
	local length = #msgBytes + 1
	for i = 1, length do
		infoM[i] = msgBytes[i - 1]
	end
	-- table 转换成 string 之后返回
	local ret = table2string(infoM)
	ret = string2hexstring(ret)
	return ret
end

-- 二进制转json
function dataToJson(jsonStr)
	if not jsonStr then
		return nil
	end
	paramsInit()
	local json = decodeJsonToTable(jsonStr)

	local deviceinfo = json["deviceinfo"]

	-- 根据设备子类型来处理协议差异
	paramsTable.deviceSubType = deviceinfo["deviceSubType"]
	if paramsTable.deviceSubType == 1 then
	end

	binData = string.lower(json["msg"]["data"])
	local status = json["status"]
	if status then
		updateGlobalPropertyValueByJson(status)
	end

	local bodyBytes = {}
	local byteData = string2table(binData)

	-- 获取消息数据类型
	dataType = string.sub(binData, 19, 22)

	bodyBytes = extractBodyBytes(byteData)

	-- 将二进制状态解析为属性值
	local ret = updateGlobalPropertyValueByByte(bodyBytes)
	local retTable = {}

	if dataType == "04ca" or dataType == "03ca" or dataType == "02ca" then
		local temTable = {}
		temTable["version"] = VALUE_VERSION
		temTable["data_type"] = dataType
		temTable["ca_dirty_level"] = paramsTable.ca_dirty_level
		temTable["ca_care_level"] = paramsTable.ca_care_level
		temTable["ca_cloud_program_status"] = paramsTable.ca_cloud_program_status
		temTable["ca_infrared_door"] = paramsTable.ca_infrared_door
		temTable["ca_cvv"] = paramsTable.ca_cvv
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
	elseif dataType == "0404" or dataType == "0202" or dataType == "0303" then
		retTable["status"] = assembleJsonByGlobalProperty()
		retTable["status"]["data_type"] = dataType
	else
		retTable["status"]["data_type"] = dataType
	end

	local ret = encodeTableToJson(retTable)
	return ret
end
