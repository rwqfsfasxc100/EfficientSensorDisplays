# This translation file is generated automatically
# Do not modify anything directly, as this will cause the file to break for translators
# Please use Translation Tracker to modify these yourself, and contact the mod author to implement them
# https://github.com/rwqfsfasxc100/TranslationTracker/releases/latest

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

const TRANSLATIONS = {
	"master_locale": "en",
	"en": {
		"FASTSENSORS_CONFIG_SECT_GENERAL": {
			"string": "General",
			"version_hash": 1354717699
		},
		"FASTSENSORS_NAME": {
			"string": "Efficient Sensor Displays",
			"version_hash": 2680414709
		},
		"FASTSENSORS_BRIEF": {
			"string": "Multithreads sensors to reduce the game's CPU strain",
			"version_hash": 1507216625
		},
		"FASTSENSORS_CONFIG_TICK_RATE": {
			"string": "Sensor tick rate (hz)",
			"version_hash": 1895391657
		},
		"FASTSENSORS_CONFIG_TICK_RATE_DESC": {
			"string": "The frequency at which sensors will be sent an update packet.\n\nThis is measured as 1 / n",
			"version_hash": 558880350
		},
		"FASTSENSORS_CONFIG_PACKET_CT": {
			"string": "Packet count",
			"version_hash": 3593071686
		},
		"FASTSENSORS_CONFIG_PACKET_CT_DESC": {
			"string": "How much to split the sensor updates by, with one packet being processed per sensor tick.\nThe higher this value, the longer it takes for sensors to update with the same tick rate.",
			"version_hash": 1648547014
		},
		"FASTSENSORS_CONFIG_NO_NULL_VALUES": {
			"string": "Only update valid sensor outputs",
			"version_hash": 933174840
		},
		"FASTSENSORS_CONFIG_NO_NULL_VALUES_DESC": {
			"string": "Prevents sensors from updating if their value would be invalid",
			"version_hash": 2838817658
		},
		"FASTSENSORS_DESC": {
			"string": "Reworks text and equipment sensors to use multiple threads to reduce the time taken per frame.\n\nFully configurable in the config menu to change how much the HUD updates, including how quickly it runs the checks, how many batches to split processing into, and stopping null sensor values from being updated.\n\nHighly granularity for update rate; can range from 225 times slower to 4 times faster than the Vanilla update rate.\n\nDoes not currently support: LIDAR, cargo scanner (both on-board and remote), autopilot overlay, manual vector display, and OMS system display.",
			"version_hash": 896990370
		}
	}
}
