ENTRY(_start)
MEMORY {
  I (rx) : ORIGIN = 0, LENGTH = 8K
  D (rw) : ORIGIN = 0x10000, LENGTH = 32K
}
SECTIONS {
  .text : { *(.text.start) *(.text*) } > I
  .data : { *(.htif) *(.rodata*) *(.srodata*) *(.data*) *(.sdata*) *(vme_subtests) } > D
  .bss : { __bss_start__ = .; *(.bss*) *(.sbss*) __bss_end__ = .; } > D
}
