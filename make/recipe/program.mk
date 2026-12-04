################################################################################
# \file program.mk
#
# \brief
# This make file is called recursively and is used to build the
# resources file system. It is expected to be run from the example directory.
#
################################################################################
# \copyright
# Copyright (c) 2018-2026, Infineon Technologies AG, or an affiliate of
# Infineon Technologies AG. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
################################################################################

ifeq ($(WHICHFILE),true)
$(info Processing $(lastword $(MAKEFILE_LIST)))
endif

_MTB_RECIPE__ADVANCED_PROGRAM_SUPPORTS_JLINK:=true
include $(MTB_TOOLS__RECIPE_DIR)/make/recipe/program_common.mk

ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR), JLink)
_MTB_RECIPE__GDB_ARGS=$(MTB_TOOLS__RECIPE_DIR)/make/scripts/$(_MTB_RECIPE__JLINK_GDBINIT_FILE)
else
_MTB_RECIPE__GDB_ARGS=$(MTB_TOOLS__RECIPE_DIR)/make/scripts/$(_MTB_RECIPE__OPENOCD_GDBINIT_FILE)
endif

_MTB_RECIPE__OPENOCD_SYMBOL_IMG=$(_MTB_RECIPE__LAST_CONFIG_TARG_FILE)
_MTB_RECIPE__OPENOCD_PROGRAM_IMG=$(_MTB_RECIPE__LAST_CONFIG_PROG_FILE)

# Multi-core application programming: always use combined HEX image
ifneq ($(_MTB_RECIPE__APP_HEX_FILE),)
_MTB_RECIPE__OPENOCD_PROGRAM_IMG=$(_MTB_RECIPE__APP_HEX_FILE)
endif

# Use custom HEX image when PROG_FILE was provided by the user
ifneq ($(PROG_FILE),)
_MTB_RECIPE__OPENOCD_PROGRAM_IMG=$(PROG_FILE)
endif

_MTB_RECIPE__OPENOCD_CUSTOM_COMMAND?=$(_MTB_RECIPE__OPENOCD_CHIP_NAME) allow_efuse_program off;

_MTB_RECIPE__OPENOCD_ERASE=init; reset init; $(_MTB_RECIPE__OPENOCD_CHIP_NAME) sflash_restrictions 1; erase_all; exit;
_MTB_RECIPE__OPENOCD_PROGRAM=$(_MTB_RECIPE__OPENOCD_CHIP_NAME) sflash_restrictions 1; program $(_MTB_RECIPE__OPENOCD_PROGRAM_IMG) verify reset exit;

_MTB_RECIPE__OPENOCD_DEBUG=$(_MTB_RECIPE__OPENOCD_CHIP_NAME).cpu.$(_MTB_RECIPE__OPENOCD_CORE) configure -rtos auto -rtos-wipe-on-reset-halt 1; $(_MTB_RECIPE__OPENOCD_EXTRA_PORT_FLAG); init; reset init;

_MTB_RECIPE__OPENOCD_ERASE_ARGS=$(_MTB_RECIPE__OPENOCD_SCRIPTS) $(_MTB_RECIPE__OPENOCD_ERASE_EXT_MEM) -c \
					"$(_MTB_RECIPE__OPENOCD_INTERFACE) $(_MTB_RECIPE__OPENOCD_PROBE_SERIAL) transport select $(_MTB_RECIPE__PROBE_INTERFACE); $(_MTB_RECIPE__OPENOCD_CM71_DISABLE_FLAG); $(_MTB_RECIPE__OPENOCD_SMIF_DISABLE); $(_MTB_RECIPE__OPENOCD_TARGET) $(_MTB_RECIPE__OPENOCD_CUSTOM_COMMAND) $(_MTB_RECIPE__OPENOCD_ERASE)"
_MTB_RECIPE__OPENOCD_PROGRAM_ARGS=$(_MTB_RECIPE__OPENOCD_SCRIPTS) $(_MTB_RECIPE__OPENOCD_QSPI) -c \
					"$(_MTB_RECIPE__OPENOCD_INTERFACE) $(_MTB_RECIPE__OPENOCD_PROBE_SERIAL) transport select $(_MTB_RECIPE__PROBE_INTERFACE); $(_MTB_RECIPE__OPENOCD_CM71_DISABLE_FLAG); $(_MTB_RECIPE__OPENOCD_TARGET) $(_MTB_RECIPE__OPENOCD_CUSTOM_COMMAND) $(_MTB_RECIPE__OPENOCD_PROGRAM)"
_MTB_RECIPE__OPENOCD_DEBUG_ARGS=$(_MTB_RECIPE__OPENOCD_SCRIPTS) $(_MTB_RECIPE__OPENOCD_QSPI) -c \
					"$(_MTB_RECIPE__OPENOCD_INTERFACE) $(_MTB_RECIPE__OPENOCD_PROBE_SERIAL) transport select $(_MTB_RECIPE__PROBE_INTERFACE); $(_MTB_RECIPE__OPENOCD_CM71_DISABLE_FLAG); $(_MTB_RECIPE__OPENOCD_TARGET) $(_MTB_RECIPE__OPENOCD_CUSTOM_COMMAND) $(_MTB_RECIPE__OPENOCD_DEBUG)"

_MTB_RECIPE__JLINK_DEBUG_ARGS=-if $(_MTB_RECIPE__PROBE_INTERFACE) -device $(_MTB_RECIPE__JLINK_DEVICE_CFG_DEBUG) -endian little -speed auto -port 2337 -swoport 2338 -telnetport 2339 -vd -ir -localhostonly 1 -singlerun -strict -timeout 0 -nogui

# Advanced Programming extra arguments
ifneq (,$(findstring CY_ENABLE_XIP_PROGRAM,$(DEFINES)))
_MTB_RECIPE__ADVANCED_PROGRAM_EXTRA_ARGS:=--sflash-restrictions 1 --qspi-enable=on
else
_MTB_RECIPE__ADVANCED_PROGRAM_EXTRA_ARGS:=--sflash-restrictions 1 --qspi-enable=off
endif

# Custom QSPI flashloader, when the application provides one. Passed for both
# KitProg3 and J-Link.
CY_QSPI_FLM_DIR_OUTPUT?=$(CY_QSPI_FLM_DIR)
ifneq ($(CY_QSPI_FLM_DIR_OUTPUT),)
_MTB_RECIPE__ADVANCED_PROGRAM_EXTRA_ARGS+=--qspi-flm "$(call mtb__path_normalize,$(patsubst %/,%,$(CY_QSPI_FLM_DIR_OUTPUT))/CAT1C_SMIF.FLM)"
endif

# For J-Link, mtb-programmer accepts the J-Link device alias in place of the MPN.
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR),JLink)
_MTB_RECIPE__ADVANCED_PROGRAM_MPN:=$(_MTB_RECIPE__JLINK_DEVICE_CFG_PROGRAM)
endif