# [license]
# SPDX-License-Identifier: LicenseRef-Proprietary
# Copyright © 2026 __hev (Benjamin Buckhurst). All Rights Reserved.
# 
# Redistribution and use in source and binary forms, with or without modification,
# are permitted provided that all following conditions are met:
# 
# 1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
# 
# 2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer
# in the documentation and/or other materials provided with the distribution.
# 
# 3. Neither the name of the copyright holder nor the names of its contributors may be used to endorse or promote products
# derived from this software without specific prior written permission.
# 
# 4. The source code and the binary form, and any modifications made to them may not be used for the purpose of input data, reference code snippets and/or files, OR used in the training of, or improvement of machine learning algorithms,
# including but not limited to artificial intelligence, natural language processing, or data mining. This condition applies to any derivatives,
# modifications, or updates based on the Software code. Any usage of the source code or the binary form may not be present in any form as data fed, inputted, or provided to an AI, or present in any AI-training dataset is considered a breach of this License.
# 
# 5. Any projects deriving work from this project MUST include a copy of this license and all other license and/or copyright agreements posed within other source material,
# all of which must be followed to its entirety. Failure to follow these licenses prohibit all modification and redistribution of the material until all licensing has been reinstated.
# 
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS “AS IS” AND ANY EXPRESS OR IMPLIED WARRANTIES,
# INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
# IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
# OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS;
# OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
# OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE,
# EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
# [/license]

extends "res://hud/Hud.gd"

# Individual sensor refs
var sensor_store : Dictionary = Dictionary()

# Store info all equivalent sensors use
var sensor_cache : Dictionary = Dictionary()

var registered_sensors : PoolStringArray = PoolStringArray()

var equipment_store : Dictionary = Dictionary()
var equipment_cache : Dictionary = Dictionary()

var registered_equipment : PoolStringArray = PoolStringArray()

onready var pointers : HevLibPointers = ModLoader._savedObjects[0]

func _ready():
	Settings.connect("settingsChanged", self, "recalculate_flicker")
	pointers.ConfigDriver.__subscribe_to_setting_change("sensor_resolution_uv", self, "FASTSENSORS_NAME", "FASTSENSORS_CONFIG_SECT_GENERAL", "sensor_tick_rate")
	pointers.ConfigDriver.__subscribe_to_setting_change("sensor_packet_uv", self, "FASTSENSORS_NAME", "FASTSENSORS_CONFIG_SECT_GENERAL", "sensor_packet_count")
	pointers.ConfigDriver.__subscribe_to_setting_change("valid_sensors_only_uv", self, "FASTSENSORS_NAME", "FASTSENSORS_CONFIG_SECT_GENERAL", "show_only_valid_outputs")
	sensor_resolution_uv(pointers.ConfigDriver.__get_value("FASTSENSORS_NAME", "FASTSENSORS_CONFIG_SECT_GENERAL", "sensor_tick_rate", 15))
	sensor_packet_uv(pointers.ConfigDriver.__get_value("FASTSENSORS_NAME", "FASTSENSORS_CONFIG_SECT_GENERAL", "sensor_packet_count", 1))
	valid_sensors_only_uv(pointers.ConfigDriver.__get_value("FASTSENSORS_NAME", "FASTSENSORS_CONFIG_SECT_GENERAL", "show_only_valid_outputs", false))

var sensor_resolution : float = 1.0 / 15.0
var packet_target : int = 1
var only_valid : bool = false

func sensor_resolution_uv(how : int):
	sensor_resolution = 1.0 / how

func sensor_packet_uv(how : int):
	packet_target = how
	Tool.deferCallInPhysics(self, "recalculate_sensor_packets", Array(), true)

func valid_sensors_only_uv(how : int):
	only_valid = how

func register_sensor_display(data : Dictionary):
	var sensor : String = data.get("sensor", "")
	if not sensor in registered_sensors:
		sensor_store[sensor] = Array()
		sensor_cache[sensor] = [float(hash(sensor)) + 1.0, sensor.hash(), 0.0, false]
		registered_sensors.append(sensor)
	var arr : Array = get_data_array(data)
	if arr:
		sensor_store[sensor].append(arr)
	hammer_sensors.append({
		"object" : self,
		"method" : "call_sensor",
		"args" : [sensor, sensor_store[sensor], sensor_cache[sensor]]
	})
	Tool.deferCallInPhysics(self, "recalculate_sensor_packets", Array(), true)

func register_equipment_display(data : Dictionary):
	var sensor : String = data.get("sensor", "")
	if not sensor in registered_equipment:
		equipment_store[sensor] = Array()
		equipment_cache[sensor] = sensor.hash()
		registered_equipment.append(sensor)
	var arr : Array = get_data_array(data)
	if arr:
		equipment_store[sensor].append(arr)
	hammer_equipment.append({
		"object" : self,
		"method" : "call_equipment",
		"args" : [sensor,equipment_store[sensor]]
	})
	Tool.deferCallInPhysics(self, "recalculate_sensor_packets", Array(), true)

var flicker : float = 600.0

var sensor_ctr : float = 0.0
func _process(delta : float):
	sensor_ctr += delta
	if sensor_ctr > sensor_resolution:
		sensor_ctr = 0
		poll_sensors(delta)

func get_data_array(dict : Dictionary) -> Array:
	var node : Node = dict.get("node", null)
	var sensor : String = dict.get("sensor", "")
	if not Tool.ovnolock(node) or sensor.empty():
		return Array()
	return [node, dict.get("booter_format","register text display %X for sensor %X: {v}" % [node.name.hash(), sensor.hash()])]

var hammer_equipment : Array = Array()
var hammer_sensors : Array = Array()

var equipment_packets : Array = Array()
var sensor_packets : Array = Array()

var lag : float = 0.0
var failRate : float = 0.0
var short : float = 0.0
var show_boot : bool = false
var poll_delta : float = 0.0

var sensor_packet_index : int = 0
var sensor_packet_wrap : int = 0

var equipment_packet_index : int = 0
var equipment_packet_wrap : int = 0

func recalculate_sensor_packets():
	if hammer_equipment:
		hammer_equipment.shuffle()
		var he_size : int = hammer_equipment.size()
		if he_size < packet_target:
			equipment_packet_wrap = he_size - 1
			equipment_packets.resize(he_size)
			for i in he_size:
				equipment_packets[i] = [hammer_equipment[i]]
		else:
			equipment_packet_wrap = packet_target - 1
			equipment_packets.resize(packet_target)
			for i in packet_target:
				equipment_packets[i] = Array()
			for i in he_size:
				equipment_packets[i % packet_target].append(hammer_equipment[i])
	
	if hammer_sensors:
		hammer_sensors.shuffle()
		var hs_size : int = hammer_sensors.size()
		if hs_size < packet_target:
			sensor_packet_wrap = hs_size - 1
			sensor_packets.resize(hs_size)
			for i in hs_size:
				sensor_packets[i] = [hammer_sensors[i]]
		else:
			sensor_packet_wrap = packet_target - 1
			sensor_packets.resize(packet_target)
			for i in packet_target:
				sensor_packets[i] = Array()
			for i in hs_size:
				sensor_packets[i % packet_target].append(hammer_sensors[i])
	

func poll_sensors(delta : float):
	if Tool.claim(ship):
		lag = getLag()
		failRate = pow(getCondition("sensors"), 2)
		short = clamp(getCondition("shortcircuit"), 0, 1)
		show_boot = bootProgress > 0 and bootProgress < bootTime and ship.isPlayerControlled()
		poll_delta = delta
		if sensor_packets:
			pointers.Threading.__run_multiple_async_operations(sensor_packets[sensor_packet_index])
		if equipment_packets:
			pointers.Threading.__request_multiple_threads(equipment_packets[equipment_packet_index])
		Tool.release(ship)
		sensor_packet_index += 1
		if sensor_packet_index > sensor_packet_wrap:
			sensor_packet_index = 0
		equipment_packet_index += 1
		if equipment_packet_index > equipment_packet_wrap:
			equipment_packet_index = 0

func getErrorFromRaw(short : float, error : float):
	return clamp(1 + (short * ((error / errorSampleSize) + pow(2 * short * randf() - 0.5, 6))), 0, 2)

func recalculate_flicker():
	flicker = (1.0 if Settings.cfg.display.reduceFlicker else 600.0)

func bootRaw(s : String, v : Dictionary = Dictionary()):
	call_deferred("emit_signal","bootMsg", s, v)

var sensorGetMutex : Mutex = Mutex.new()
var updateWarningLevelMutex : Mutex = Mutex.new()

const regular_frame_interval = 1.0 / 15.0

func call_sensor(sensor : String, store : Array, cache : Array):
	var vis : Array = Array()
	for i in store:
		var box : CanvasItem = i[0]
		if ((not "enabled" in box or box.enabled) and box.is_visible_in_tree()) or box.alwaysUpdate:
			vis.append(i)
	if vis:
		var readout = null
		var runErr : bool = cache[3]
		if cache[2] > 0.0:
			cache[2] -= poll_delta
		elif (0.5 * (sin(getRawError((cache[0]), flicker)) + 1.0)) < failRate:
			runErr = true
			if only_valid:
				cache[2] = regular_frame_interval * 10.0
			else:
				cache[2] = regular_frame_interval
		else:
			runErr = false
		cache[3] = runErr
		if show_boot:
			if runErr:
				bootRaw("Sensor %X ERROR" % cache[1])
			elif bootProgress + randFluc * randf() < bootTime:
				bootRaw("Sensor %X FAILED" % cache[1])
		elif not runErr:
			sensorGetMutex.lock()
			readout = ship.sensorGet(sensor)
			sensorGetMutex.unlock()
		if readout != null:
			readout *= getErrorFromRaw(short, getRawError((cache[0]), flicker))
			if show_boot:
				bootRaw("Sensor %X SUCCESS: {v}" % cache[1], {"v" : "%.2f" % readout})
		elif only_valid:return
		for entry in vis:
			if show_boot and readout != null and pow(randf(), 4.0) > lag:
				bootRaw(entry[1], {"v" : "%.3f" % readout})
			else:
				var box : CanvasItem = entry[0]
				if is_instance_valid(box) and not box.is_queued_for_deletion():
					box.display_sensor(readout, poll_delta)

var equipmentGetMutex : Mutex = Mutex.new()

func call_equipment(sensor : String, store : Array):
	equipmentGetMutex.lock()
	var sys = getSystem(sensor)
	equipmentGetMutex.unlock()
	if sys:
		var vis : Array = Array()
		for i in store:
			var box : CanvasItem = i[0]
			if (is_instance_valid(box) and not box.is_queued_for_deletion() and box.is_visible_in_tree()):
				var power : float = sys.power
				var status : float = sys.status
				if show_boot:
					bootRaw(i[1], {"s" : status, "p" : "%.2f" % power})
				else:
					box.display_sensor(sys.enabled, power, status)
