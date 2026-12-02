# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: D:\github\AMBA-AXI-study\CH4_AXI_UART\vitis_workspace_3\hello_uart_system\_ide\scripts\debugger_hello_uart-default.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source D:\github\AMBA-AXI-study\CH4_AXI_UART\vitis_workspace_3\hello_uart_system\_ide\scripts\debugger_hello_uart-default.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -filter {jtag_cable_name =~ "Digilent Basys3 210183B9AD3EA" && level==0 && jtag_device_ctx=="jsn-Basys3-210183B9AD3EA-0362d093-0"}
fpga -file D:/github/AMBA-AXI-study/CH4_AXI_UART/vitis_workspace_3/hello_uart/_ide/bitstream/uart_design_1_wrapper.bit
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
loadhw -hw D:/github/AMBA-AXI-study/CH4_AXI_UART/vitis_workspace_3/uart_design_1_wrapper/export/uart_design_1_wrapper/hw/uart_design_1_wrapper.xsa -regs
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow D:/github/AMBA-AXI-study/CH4_AXI_UART/vitis_workspace_3/hello_uart/Debug/hello_uart.elf
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
con
