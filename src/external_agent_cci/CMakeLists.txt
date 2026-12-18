#
# Copyright 2025 Comcast Cable Communications Management, LLC

# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0

# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# SPDX-License-Identifier: Apache-2.0
#
#

cmake_minimum_required(VERSION 3.10)
project(external_agent_cci)

# Recursively find all .cpp files in the subproject
#file(GLOB_RECURSE SUBPROJECT_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/*.cpp)
file(GLOB_RECURSE SUBPROJECT_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/wlan_ext_emu_test_step_param_iperf_server.cpp ${CMAKE_CURRENT_SOURCE_DIR}/*.cpp)

# Add library target for the subproject with discovered source files
add_executable(${EXECUTABLE_NAME} ${SUBPROJECT_SOURCES} ${MAIN_SRC})

# Set include directories
target_include_directories(${EXECUTABLE_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/http_server ${CMAKE_CURRENT_SOURCE_DIR}/ext_inc)

target_link_libraries(${EXECUTABLE_NAME}
    pcap rdk_wifihal  wifi_transportprotocolanalyser stdc++fs cjson pthread rbus curl syscfg secure_wrapper)
