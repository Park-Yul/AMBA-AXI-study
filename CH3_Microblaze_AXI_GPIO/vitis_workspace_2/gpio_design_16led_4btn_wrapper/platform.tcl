# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct V:\AMBA_Bus\20261120_2_Microblaze_AXI_GPIO\vitis_workspace_2\gpio_design_16led_4btn_wrapper\platform.tcl
# 
# OR launch xsct and run below command.
# source V:\AMBA_Bus\20261120_2_Microblaze_AXI_GPIO\vitis_workspace_2\gpio_design_16led_4btn_wrapper\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {gpio_design_16led_4btn_wrapper}\
-hw {V:\AMBA_Bus\20261120_2_Microblaze_AXI_GPIO\xsa\gpio_design_16led_4btn_wrapper.xsa}\
-fsbl-target {psu_cortexa53_0} -out {V:/AMBA_Bus/20261120_2_Microblaze_AXI_GPIO/vitis_workspace_2}

platform write
domain create -name {standalone_microblaze_0} -display-name {standalone_microblaze_0} -os {standalone} -proc {microblaze_0} -runtime {cpp} -arch {32-bit} -support-app {empty_application}
platform generate -domains 
platform active {gpio_design_16led_4btn_wrapper}
platform generate -quick
platform generate
