# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: D:\github\AMBA-AXI-mini-project\CH1_AXI_SPI_FND_Controller\vitis_workspace_2\axi_spi_fnd_controller_system\_ide\scripts\debugger_axi_spi_fnd_controller-default.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source D:\github\AMBA-AXI-mini-project\CH1_AXI_SPI_FND_Controller\vitis_workspace_2\axi_spi_fnd_controller_system\_ide\scripts\debugger_axi_spi_fnd_controller-default.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -filter {jtag_cable_name =~ "Digilent Basys3 210183B9AD3EA" && level==0 && jtag_device_ctx=="jsn-Basys3-210183B9AD3EA-0362d093-0"}
fpga -file D:/github/AMBA-AXI-mini-project/CH1_AXI_SPI_FND_Controller/vitis_workspace_2/axi_spi_fnd_controller/_ide/bitstream/spi_design1_wrapper_2.bit
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
loadhw -hw D:/github/AMBA-AXI-mini-project/CH1_AXI_SPI_FND_Controller/vitis_workspace_2/spi_design1_wrapper_2/export/spi_design1_wrapper_2/hw/spi_design1_wrapper_2.xsa -regs
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow D:/github/AMBA-AXI-mini-project/CH1_AXI_SPI_FND_Controller/vitis_workspace_2/axi_spi_fnd_controller/Debug/axi_spi_fnd_controller.elf
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
con
