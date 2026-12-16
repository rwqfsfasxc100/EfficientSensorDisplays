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

extends "res://hud/circularReadout.gd"

func _ready():
	if not reader.has_method("register_sensor_display"):
		return
	
	unbind_vis()
	
	reader.register_sensor_display({
		"sensor":sensor,
		"node":self,
		"booter_format":"register graphical display %X for sensor %X: {v}" % [name.hash(), sensor.hash()],
	})

func unbind_vis():
	yield(self, "setup")
	disconnect("visibility_changed", self, "_visibilityChanged")
	set_process(false)
	set_physics_process(false)

var display_mutex : Mutex = Mutex.new()
func display_sensor(readout, delta : float):
	display_mutex.lock()
	if flash > 0:
		flash -= delta
		flashing += delta
	
	if recheckWarningLevels:
		reader.updateWarningLevelMutex.lock()
		readWarningLevels()
		reader.updateWarningLevelMutex.unlock()
	if readout == null:
		if not physical:
			self_modulate = errColor
			value = 0
		display_mutex.unlock()
		return
	var color : Color = okColor
	if readout < minWarn or readout > maxWarn:
		color = warnColor
	if readout < minErr or readout > maxErr:
		color = errColor
		if not alerted:
			ship.soundAlert()
			alerted = true
			flash = flashTime
	else:
		alerted = false
		flash = 0
	if flash > 0:
		if flashing > flashingTime:
			flashOnOff = not flashOnOff
			flashing = 0
		if flashOnOff:
			color.a = flashAlpha
	self_modulate = color
	value = abs(readout) if absolute else readout
	display_mutex.unlock()

signal setup
func _visibilityChanged():
	._visibilityChanged()
	emit_signal("setup")

