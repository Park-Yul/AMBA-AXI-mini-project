# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct D:\github\AMBA-AXI-mini-project\CH1_AXI_SPI_FND_Controller\vitis_workspace_2\spi_design1_wrapper_2\platform.tcl
# 
# OR launch xsct and run below command.
# source D:\github\AMBA-AXI-mini-project\CH1_AXI_SPI_FND_Controller\vitis_workspace_2\spi_design1_wrapper_2\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {spi_design1_wrapper_2}\
-hw {D:\github\AMBA-AXI-mini-project\CH1_AXI_SPI_FND_Controller\xsa\spi_design1_wrapper_2.xsa}\
-fsbl-target {psu_cortexa53_0} -out {D:/github/AMBA-AXI-mini-project/CH1_AXI_SPI_FND_Controller/vitis_workspace_2}

platform write
domain create -name {standalone_microblaze_0} -display-name {standalone_microblaze_0} -os {standalone} -proc {microblaze_0} -runtime {cpp} -arch {32-bit} -support-app {empty_application}
platform generate -domains 
platform active {spi_design1_wrapper_2}
platform generate -quick
platform generate
