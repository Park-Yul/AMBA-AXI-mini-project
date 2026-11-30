onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib spi_design1_opt

do {wave.do}

view wave
view structure
view signals

do {spi_design1.udo}

run -all

quit -force
