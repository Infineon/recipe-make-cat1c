################################################################################
# \file recipe_ide.mk
#
# \brief
# This make file defines the IDE export variables and target.
#
################################################################################
# \copyright
# Copyright (c) 2022-2026, Infineon Technologies AG, or an affiliate of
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

MTB_RECIPE__IDE_SUPPORTED:=eclipse vscode uvision5 ewarm8

ifeq ($(MTB_TYPE),PROJECT)
_MTB_RECIPE__IS_MULTI_CORE_APPLICATION:=true
endif

# This is used for combiner-signer single-core projects in order to add proper Erase tasks to VSCode.
_MTB_RECIPE__VSCODE_TASKS_ERASE_MEMORIES_SUPPORTED:=internal external

_MTB_RECIPE__IDE_EXPORT_INTERFACE_VERSION=interface_version_4
_MTB_RECIPE__IDE_RECIPE_DIR:=$(MTB_TOOLS__RECIPE_DIR)/make/recipe/$(_MTB_RECIPE__IDE_EXPORT_INTERFACE_VERSION)
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR),KitProg3)
_MTB_RECIPE__HIDE_ADVANCED_PROGRAM:=false
endif
include $(_MTB_RECIPE__IDE_RECIPE_DIR)/recipe_ide_common.mk

##############################################
# Eclipe VSCode
##############################################
_MTB_RECIPE__VSCODE_MULTI_CORE_PRJ_TASKS_JSON:=$(_MTB_RECIPE__IDE_CORE_SCRIPT_DIR)/vscode/dependencies_tasks.json
_MTB_RECIPE__VSCODE_MULTI_CORE_APP_TASKS_JSON:=$(_MTB_RECIPE__IDE_CORE_SCRIPT_DIR)/vscode/tasks.json
_MTB_RECIPE__VSCODE_SINGLE_CORE_APP_TASKS_JSON:=$(_MTB_RECIPE__IDE_CORE_SCRIPT_DIR)/vscode/tasks.json

_MTB_RECIPE__VSCODE_MULTI_CORE_PRJ_LAUNCH_JSON:=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/vscode/CMx/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/launch.json
_MTB_RECIPE__VSCODE_MULTI_CORE_APP_LAUNCH_JSON:=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/vscode/Application/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/launch.json
_MTB_RECIPE__VSCODE_SINGLE_CORE_APP_LAUNCH_JSON:=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/vscode/CMx/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/launch.json

_MTB_RECIPE__IDE_TEXT_DATA_FILE=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_ide_text_data.txt

CY_QSPI_FLM_DIR_OUTPUT?=$(CY_QSPI_FLM_DIR)
ifeq ($(CY_QSPI_FLM_DIR_OUTPUT),)
_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER=
_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER_WITH_FLAG=
else
_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER=set QSPI_FLASHLOADER $(patsubst %/,%,$(CY_QSPI_FLM_DIR_OUTPUT))/CAT1C_SMIF.FLM
_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER_APPLICATION=set QSPI_FLASHLOADER $(patsubst ../%/,%,$(CY_QSPI_FLM_DIR_OUTPUT))/CAT1C_SMIF.FLM
_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER_WITH_FLAG=-c &quot;$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER)&quot;&\#13;&\#10;
_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER_APPLICATION_WITH_FLAG=-c &quot;$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER_APPLICATION)&quot;&\#13;&\#10;
endif


ifneq (,$(findstring CM7,$(MTB_RECIPE__CORE_NAME)))
ifeq ($(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION),true)
_MTB_RECIPE__VSCODE_CORE_NAME=$(MTB_RECIPE__CORE_NAME)
else
_MTB_RECIPE__VSCODE_CORE_NAME=CM7
endif
endif

_MTB_RECIPE__VSCODE_TEMPLATE_META_DATA_FILE:=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_vscode_template_meta_data.txt
_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE:=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_vscode_template_regex_data.txt
vscode_generate: recipe_vscode_text_replacement_data_file recipe_vscode_meta_data_file recipe_vscode_regex_replacement_data_file
vscode_generate: MTB_CORE__EXPORT_CMDLINE += -textdata $(_MTB_RECIPE__IDE_TEXT_DATA_FILE) -metadata $(_MTB_RECIPE__VSCODE_TEMPLATE_META_DATA_FILE) -textregexdata $(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE)

recipe_vscode_text_replacement_data_file:
	$(call mtb__file_write,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__DEVICE_PROGRAM&&=$(_MTB_RECIPE__JLINK_DEVICE_CFG_PROGRAM))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__DEVICE_DEBUG&&=$(_MTB_RECIPE__JLINK_DEVICE_CFG_DEBUG))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_CHIP&&=$(_MTB_RECIPE__OPENOCD_CHIP_NAME))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__QSPI_CFG_PATH&&=$(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__QSPI_CFG_PATH_APPLICATION&&=$(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH_APPLICATION))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__QSPI_FLASHLOADER&&=$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__QSPI_FLASHLOADER_APPLICATION&&=$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER_APPLICATION))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__FIRST_APP_NAME&&=$(word 1,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__SECOND_APP_NAME&&=$(word 2,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__THIRD_APP_NAME&&=$(word 3,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__FOURTH_APP_NAME&&=$(word 4,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__FIFTH_APP_NAME&&=$(word 5,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__MCU_NAME&&=$(_MTB_RECIPE__MCU_NAME))
ifeq ($(MTB_RECIPE__CORE),CM0P)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__TARGET_PROCESSOR_NAME&&=CM0+)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__TARGET_PROCESSOR_NUMBER&&=0)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__LAUNCH_RESET_TYPE&&=init)
endif
ifeq ($(MTB_RECIPE__CORE),CM7)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__TARGET_PROCESSOR_NAME&&=$(_MTB_RECIPE__VSCODE_CORE_NAME))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__LAUNCH_RESET_TYPE&&=run)
endif
ifeq ($(MTB_RECIPE__CORE_NAME),CM7_0)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__TARGET_PROCESSOR_NUMBER&&=1)
else ifeq ($(MTB_RECIPE__CORE_NAME),CM7_1)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__TARGET_PROCESSOR_NUMBER&&=2)
else ifeq ($(MTB_RECIPE__CORE_NAME),CM7_2)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__TARGET_PROCESSOR_NUMBER&&=3)
else ifeq ($(MTB_RECIPE__CORE_NAME),CM7_3)
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__TARGET_PROCESSOR_NUMBER&&=4)
endif
ifeq (true,$(_MTB_RECIPE__HAS_SINGLE_CM7))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__PROCESSOR_COUNT&&=2)
else
ifneq (,$(_MTB_RECIPE__IS_TVIIBH16M_DEVICE))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__PROCESSOR_COUNT&&=5)
else
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__PROCESSOR_COUNT&&=3)
endif
endif

define vscode_apply_cm7_regex
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM7 Only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM7_0 Only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM7_1 Only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM7_2 Only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM7_3 Only//.*$$=)
endef

define vscode_apply_multicore_regex
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//dual-core only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//triple-core only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//quad-core only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//penta-core only//.*$$=)
endef

recipe_vscode_regex_replacement_data_file:
ifeq (CM7,$(MTB_RECIPE__CORE))
	$(call mtb__file_write,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//CM7 Only//(.*)$$=\1\2)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//$(MTB_RECIPE__CORE_NAME) Only//(.*)$$=\1\2)
else
	$(call mtb__file_write,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM7 Only//.*$$=)
endif
	$(vscode_apply_cm7_regex)
ifeq (true,$(_MTB_RECIPE__HAS_SINGLE_CM7))
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//triple-core only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//dual-core only//(.*)$$=\1\2)
else
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//triple-core only//(.*)$$=\1\2)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//dual-core only//.*$$=)
ifeq ($(MTB_RECIPE__CORE_NAME),CM7_2)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//quad-core only//(.*)$$=\1\2)
endif
ifeq ($(MTB_RECIPE__CORE_NAME),CM7_3)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//penta-core only//(.*)$$=\1\2)
endif
endif
ifeq (true,$(_MTB_RECIPE__TVII_DEVICE))
ifneq (,$(filter true,$(_MTB_RECIPE__IS_TVIIC2D4M_DEVICE) $(_MTB_RECIPE__IS_TVIIC2D6M_DEVICE)))
ifeq ($(MTB_RECIPE__CORE),CM0P)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//CM0 TVIIC2D only//(.*)$$=\1\2)
else
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM0 TVIIC2D only//.*$$=)
endif
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//traveo only//.*$$=)
else
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^(.*)//traveo only//(.*)$$=\1\2)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM0 TVIIC2D only//.*$$=)
endif
else
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//traveo only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_REGEX_DATA_FILE),^.*//CM0 TVIIC2D only//.*$$=)
endif
ifeq (,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))
	$(vscode_apply_multicore_regex)
else
ifneq (,$(_MTB_RECIPE__IS_LAST_PRJ))
	$(vscode_apply_multicore_regex)
endif
endif

recipe_vscode_meta_data_file:
	$(call mtb__file_write,$(_MTB_RECIPE__VSCODE_TEMPLATE_META_DATA_FILE),)
ifneq (,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))
ifneq (,$(_MTB_RECIPE__IS_FIRST_PRJ))
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/vscode/Application/openocd.tcl=../openocd.tcl)
endif #(,$(_MTB_RECIPE__IS_FIRST_PRJ))
endif
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR),KitProg3)
	$(call mtb__file_append,$(_MTB_RECIPE__VSCODE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/vscode/CMx/openocd.tcl=openocd.tcl)
endif

.PHONY: recipe_vscode_text_replacement_data_file recipe_vscode_meta_data_file recipe_vscode_regex_replacement_data_file

##############################################
# Eclipse
##############################################
_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE:=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_eclipse_template_meta_data.txt
_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE:=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_eclipse_template_regex_data.txt
eclipse_generate: recipe_eclipse_text_replacement_data_file recipe_eclipse_meta_data_file recipe_eclipse_regex_replacement_data_file
eclipse_generate: MTB_CORE__EXPORT_CMDLINE += -textdata $(_MTB_RECIPE__IDE_TEXT_DATA_FILE) -metadata $(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE) -textregexdata $(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE)

recipe_eclipse_text_replacement_data_file:
	$(call mtb__file_write,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_SECOND_RESET&&=$(_MTB_RECIPE__OPENOCD_SECOND_RESET_TYPE))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_RUN_RESTART_DEBUG_CMD&&=$(_MTB_RECIPE__OPENOCD_RUN_RESTART_CMD_DEBUG_ECLIPSE))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_RUN_RESTART_ATTACH_CMD&&=$(_MTB_RECIPE__OPENOCD_RUN_RESTART_CMD_ATTACH_ECLIPSE))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_PORT_SELECT&&=$(_MTB_RECIPE__OPENOCD_EXTRA_PORT_ECLIPSE))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__CORE&&=$(_MTB_RECIPE__OPENOCD_CORE))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_CORE_PORT_SELECT&&=$(_MTB_RECIPE__OPENOCD_CORE_PORT))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_CM71_FLAG&&=$(_MTB_RECIPE__OPENOCD_CM71_DISABLE_ECLIPSE))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__OPENOCD_CHIP&&=$(_MTB_RECIPE__OPENOCD_CHIP_NAME))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__QSPI_CFG_PATH&&=$(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH_WITH_FLAG))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__QSPI_FLASHLOADER&&=$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER_WITH_FLAG))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__FIRST_APP_NAME&&=$(word 1,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__SECOND_APP_NAME&&=$(word 2,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__THIRD_APP_NAME&&=$(word 3,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__FOURTH_APP_NAME&&=$(word 4,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__FIFTH_APP_NAME&&=$(word 5,$(MTB_APPLICATION_SUBPROJECTS)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__PRJ_NAME&&=$(_MTB_RECIPE__ECLIPSE_PROJECT_NAME))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__ADD_SYMBOL_FILE_CMD&&=)
ifneq (,$(findstring CY_ENABLE_XIP_PROGRAM, $(DEFINES)))
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__PGMGUI_QSPI_ENABLE&&=on)
else
	$(call mtb__file_append,$(_MTB_RECIPE__IDE_TEXT_DATA_FILE),&&_MTB_RECIPE__PGMGUI_QSPI_ENABLE&&=off)
endif

recipe_eclipse_meta_data_file:
	$(call mtb__file_write,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),UUID=&&PROJECT_UUID&&)
ifeq (true,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),APPLICATION_UUID=&&APPLICATION_UUID&&)
ifneq (,$(_MTB_RECIPE__IS_FIRST_PRJ))
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),UPDATE_APPLICATION_PREF_FILE=1)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/eclipse/Application/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)=../.mtbLaunchConfigs)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/App/internal=../.mtbLaunchConfigs)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/App/external=../.mtbLaunchConfigs)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/App/flash/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/multicore=../.mtbLaunchConfigs)
else
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=../.mtbLaunchConfigs=../.mtbLaunchConfigs)
endif #(,$(_MTB_RECIPE__IS_FIRST_PRJ))
ifeq ($(MTB_COMBINE_SIGN_$(_MTB_RECIPE__IDE_PRJ_DIR_NAME)_HEX_FILES),)
ifeq ($(MTB_RECIPE__CORE),CM7)
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR),KitProg3)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/flash/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/multicore/Add $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch=.mtbLaunchConfigs/$(_MTB_RECIPE__ECLIPSE_PROJECT_NAME) $(_MTB_RECIPE__ADD_CONFIG_NAME) $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch)
endif
endif
endif
else #(true,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/single/internal=.mtbLaunchConfigs)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/single/external=.mtbLaunchConfigs)
endif #(true,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))
ifeq ($(MTB_COMBINE_SIGN_$(_MTB_RECIPE__IDE_PRJ_DIR_NAME)_HEX_FILES),)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/flash/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/any=.mtbLaunchConfigs)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/any=.mtbLaunchConfigs)
endif
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR),KitProg3)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/eclipse/$(MTB_RECIPE__CORE)/KitProg3/advanced=.mtbLaunchConfigs)
endif

recipe_eclipse_regex_replacement_data_file:
ifeq (true,$(_MTB_RECIPE__HAS_SINGLE_CM7))
	$(call mtb__file_write,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE),^.*//triple-core only//.*$$=)
endif
ifeq ($(MTB_RECIPE__CORE_NAME),CM7_1)
	$(call mtb__file_write,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE),^(.*)//triple-core only//(.*)$$=\1\2)
else ifeq ($(MTB_RECIPE__CORE_NAME),CM7_2)
	$(call mtb__file_write,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE),^(.*)//quad-core only//(.*)$$=\1\2)
else ifeq ($(MTB_RECIPE__CORE_NAME),CM7_3)
	$(call mtb__file_write,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE),^(.*)//penta-core only//(.*)$$=\1\2)
endif
ifneq (,$(_MTB_RECIPE__IS_LAST_PRJ))
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE),^.*//triple-core only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE),^.*//quad-core only//.*$$=)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_TEMPLATE_REGEX_DATA_FILE),^.*//penta-core only//.*$$=)
endif

.PHONY: recipe_eclipse_text_replacement_data_file recipe_eclipse_meta_data_file recipe_eclipse_regex_replacement_data_file

##############################################
# UV
##############################################
_MTB_RECIPE__CMSIS_ARCH_NAME:=CAT1C_DFP
_MTB_RECIPE__CMSIS_VENDOR_NAME:=Infineon
_MTB_RECIPE__CMSIS_VENDOR_ID:=7

# Define _MTB_RECIPE__CMSIS_PNAME for export into uVision
_MTB_RECIPE__CMSIS_PNAME:=$(patsubst CM7_%,Cortex-M7-%,$(filter CM7_%,$(MTB_RECIPE__CORE_NAME)))
ifeq ($(MTB_RECIPE__CORE_NAME),CM0P_0)
_MTB_RECIPE__CMSIS_PNAME:=Cortex-M0p
endif

# Program.ini file
_MTB_RECIPE__PROGRAM_INI_FILE:=$(MTB_TOOLS__PRJ_DIR)/program.ini

ifneq (,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))
ifeq (CM0P,$(MTB_RECIPE__CORE))
uvision5: recipe_uvision_program_ini_file
recipe_uvision_program_ini_file:
	$(call mtb__file_write,$(_MTB_RECIPE__PROGRAM_INI_FILE),LOAD ..\proj_cm7_0\proj_cm7_0_Objects\proj_cm7_0.axf)
ifeq (,$(_MTB_RECIPE__HAS_SINGLE_CM7))
	$(call mtb__file_append,$(_MTB_RECIPE__PROGRAM_INI_FILE),LOAD ..\proj_cm7_1\proj_cm7_1_Objects\proj_cm7_1.axf)
endif #(,$(_MTB_RECIPE__HAS_SINGLE_CM7))
ifneq (,$(_MTB_RECIPE__IS_TVIIBH16M_DEVICE))
	$(call mtb__file_append,$(_MTB_RECIPE__PROGRAM_INI_FILE),LOAD ..\proj_cm7_2\proj_cm7_2_Objects\proj_cm7_2.axf)
	$(call mtb__file_append,$(_MTB_RECIPE__PROGRAM_INI_FILE),LOAD ..\proj_cm7_3\proj_cm7_3_Objects\proj_cm7_3.axf)
endif #(,$(_MTB_RECIPE__IS_TVIIBH16M_DEVICE))
endif #(CM0P,$(MTB_RECIPE__CORE))
endif #(,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))

# uVision build data file
_MTB_RECIPE__UVISION_BUILD_DATA_FILE:=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_ide_build_data.txt

uvision5: MTB_CORE__EXPORT_CMDLINE += -build_data $(_MTB_RECIPE__UVISION_BUILD_DATA_FILE)
uvision5: recipe_uvision_build_data_file

recipe_uvision_build_data_file:
	$(call mtb__file_write,$(_MTB_RECIPE__UVISION_BUILD_DATA_FILE),LINKER_SCRIPT=$(MTB_RECIPE__LINKER_SCRIPT))
	$(call mtb__file_append,$(_MTB_RECIPE__UVISION_BUILD_DATA_FILE),LDFLAGS=$(_MTB_RECIPE__XMC7__LDFLAGS))
	$(call mtb__file_append,$(_MTB_RECIPE__UVISION_BUILD_DATA_FILE),FPU=$(_MTB_RECIPE_CMSIS__DFPU))
.PHONY: recipe_uvision_build_data_file

# UVision DFP data file
_MTB_RECIPE__UVISION_DFP_DATA_FILE:=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_ide_dfp_data.txt

uvision5: recipe_uvision_dfp_data_file
uvision5: MTB_CORE__EXPORT_CMDLINE += -dfp_data $(_MTB_RECIPE__UVISION_DFP_DATA_FILE)

recipe_uvision_dfp_data_file:
	$(call mtb__file_write,$(_MTB_RECIPE__UVISION_DFP_DATA_FILE),DEVICE=$(DEVICE))
	$(call mtb__file_append,$(_MTB_RECIPE__UVISION_DFP_DATA_FILE),DFP_NAME=$(_MTB_RECIPE__CMSIS_ARCH_NAME))
	$(call mtb__file_append,$(_MTB_RECIPE__UVISION_DFP_DATA_FILE),VENDOR_NAME=$(_MTB_RECIPE__CMSIS_VENDOR_NAME))
	$(call mtb__file_append,$(_MTB_RECIPE__UVISION_DFP_DATA_FILE),VENDOR_ID=$(_MTB_RECIPE__CMSIS_VENDOR_ID))
	$(call mtb__file_append,$(_MTB_RECIPE__UVISION_DFP_DATA_FILE),PNAME=$(_MTB_RECIPE__CMSIS_PNAME))
.PHONY: recipe_uvision_program_ini_file recipe_uvision_dfp_data_file

##############################################
# EW
##############################################
ifeq (true,$(_MTB_RECIPE__TVII_DEVICE))
_MTB_RECIPE__IAR_CORE_PREFIX:=_
else
_MTB_RECIPE__IAR_CORE_PREFIX:=
endif

ifeq ($(MTB_RECIPE__CORE),CM7)
ifneq (,$(filter true,$(_MTB_RECIPE__TVII_DEVICE) $(_MTB_RECIPE__HAS_SINGLE_CM7)))
_MTB_RECIPE__IAR_CORE_SUFFIX=$(_MTB_RECIPE__IAR_CORE_PREFIX)M7
else ifneq (,$(filter CM7_0 CM7_1,$(MTB_RECIPE__CORE_NAME)))
_MTB_RECIPE__IAR_CORE_SUFFIX=$(patsubst CM%,M%,$(MTB_RECIPE__CORE_NAME))
endif
else ifeq ($(MTB_RECIPE__CORE),CM0P)
_MTB_RECIPE__IAR_CORE_SUFFIX=$(_MTB_RECIPE__IAR_CORE_PREFIX)M0+
endif

_MTB_RECIPE__EWARM_BUILD_DATA_FILE:=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/recipe_ide_build_data.txt

ewarm8: MTB_CORE__EXPORT_CMDLINE += -build_data $(_MTB_RECIPE__EWARM_BUILD_DATA_FILE)
ewarm8: recipe_ewarm_build_data_file

recipe_ewarm_build_data_file:
	$(call mtb__file_write,$(_MTB_RECIPE__EWARM_BUILD_DATA_FILE),LINKER_SCRIPT=$(MTB_RECIPE__LINKER_SCRIPT))
	$(call mtb__file_append,$(_MTB_RECIPE__EWARM_BUILD_DATA_FILE),LDFLAGS=$(_MTB_RECIPE__XMC7__LDFLAGS))
.PHONY: recipe_ewarm_build_data_file

##############################################
# Combiner/Signer Integration
##############################################

ifneq ($(MTB_COMBINE_SIGN_$(_MTB_RECIPE__IDE_PRJ_DIR_NAME)_HEX_FILES),)
_MTB_RECIPE__VSCODE_CS_TASKS_JSON:=$(_MTB_RECIPE__IDE_CORE_SCRIPT_DIR)/vscode/tasks_program_sign_combine.json
_MTB_RECIPE__VSCODE_CS_LAUNCH_JSON:=$(_MTB_RECIPE__IDE_TEMPLATE_DIR)/vscode/CMx/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/launch_combine_sign.json

_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE=$(MTB_TOOLS__OUTPUT_CONFIG_DIR)/eclipse_combine_sign_meta_data.txt
_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME:=.mtbLaunchConfigs/$(_MTB_RECIPE__ECLIPSE_APPLICATION_NAME).&&MTB_COMBINE_SIGN_&&IDX&&_CONFIG_NAME&&

eclipse_generate: MTB_CORE__EXPORT_CMDLINE += -metadata $(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE)
eclipse_generate: recipe_eclipse_combine_sign_meta

recipe_eclipse_combine_sign_meta:
	$(call mtb__file_write,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE))
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/flash/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/combine_sign/Debug.launch=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) Debug $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/flash/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/combine_sign/Attach.launch=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) Attach $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/combine_sign/Program.launch=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) Program $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch)
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR),KitProg3)
ifeq ($(MTB_RECIPE__CORE),CM7)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPLACE=$(_MTB_RECIPE__IDE_RECIPE_DIR)/Proj/flash/$(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR)/multicore/Add $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) $(_MTB_RECIPE__ADD_CONFIG_NAME) $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch)
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPEAT=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) $(_MTB_RECIPE__ADD_CONFIG_NAME) $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch=$(MTB_COMBINE_SIGN_$(_MTB_RECIPE__IDE_PRJ_DIR_NAME)_HEX_FILES))
endif
endif
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPEAT=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) Debug $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch=$(MTB_COMBINE_SIGN_$(_MTB_RECIPE__IDE_PRJ_DIR_NAME)_HEX_FILES))
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPEAT=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) Attach $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch=$(MTB_COMBINE_SIGN_$(_MTB_RECIPE__IDE_PRJ_DIR_NAME)_HEX_FILES))
	$(call mtb__file_append,$(_MTB_RECIPE__ECLIPSE_COMBINE_SIGN_META_DATA_FILE),TEMPLATE_REPEAT=$(_MTB_RECIPE__ECLIPSE_CS_DST_BASE_NAME) Program $(_MTB_RECIPE__PROGRAM_INTERFACE_LAUNCH_SUFFIX).launch=$(MTB_COMBINE_SIGN_$(_MTB_RECIPE__IDE_PRJ_DIR_NAME)_HEX_FILES))

endif
