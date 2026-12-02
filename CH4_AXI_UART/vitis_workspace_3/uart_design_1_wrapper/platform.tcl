# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct D:\github\AMBA-AXI-study\CH4_AXI_UART\vitis_workspace_3\uart_design_1_wrapper\platform.tcl
# 
# OR launch xsct and run below command.
# source D:\github\AMBA-AXI-study\CH4_AXI_UART\vitis_workspace_3\uart_design_1_wrapper\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {uart_design_1_wrapper}\
-hw {D:\github\AMBA-AXI-study\CH4_AXI_UART\xsa\uart_design_1_wrapper.xsa}\
-fsbl-target {psu_cortexa53_0} -out {D:/github/AMBA-AXI-study/CH4_AXI_UART/vitis_workspace_3}

platform write
domain create -name {standalone_microblaze_0} -display-name {standalone_microblaze_0} -os {standalone} -proc {microblaze_0} -runtime {cpp} -arch {32-bit} -support-app {empty_application}
platform generate -domains 
platform active {uart_design_1_wrapper}
platform generate -quick
platform generate
platform config -updatehw {D:/github/AMBA-AXI-study/CH4_AXI_UART/xsa/uart_design_1_wrapper_2.xsa}
