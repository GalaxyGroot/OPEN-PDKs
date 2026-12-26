# OPEN-PDKs

A Docker image with three open PDKs, for rMagic, rSVsim and the [`asic-tools`](https://github.com/GalaxyGroot/ASIC-TOOLS) image:

| PDK | Process |
|---|---|
| `sky130A` | SkyWater SKY130 |
| `ihp-sg13g2` | IHP 130 nm SiGe BiCMOS |
| `ihp-sg13cmos5l` | IHP 130 nm CMOS |

The examples say `open-pdks`: use `ghcr.io/galaxygroot/open-pdks`, or build it yourself:

```sh
docker pull ghcr.io/galaxygroot/open-pdks
```

The image holds files, not programs. Copy them to a folder on your computer (about 1.3 GB):

```sh
docker run --rm -v D:/pdks:/out open-pdks                # all three
docker run --rm -v D:/pdks:/out open-pdks sky130A        # one
docker run --rm open-pdks list                           # versions and sizes
```

Files of an earlier copy are overwritten.

## Use

```sh
rmagic -rcfile D:/pdks/sky130A/libs.tech/magic/sky130A.magicrc
```

In rMagic, with the `asic-tools` image:

```tcl
edatools docker asic-tools
lvs my_cell.spice D:/pdks/sky130A/libs.tech/netgen/sky130A_setup.tcl
irsim start D:/pdks/sky130A/libs.tech/irsim/sky130A_tt_nom_27.prm
```

If `PDK_ROOT` is set, it must be the folder that holds the PDKs; it need not be set.

ngspice:

- SKY130 needs `set ngbehavior=hsa` in `.spiceinit`; with `ps` its `.lib` lines are not understood.
- IHP's transistor models (`.osdi` files) are programs for 64-bit Linux on Intel/AMD. Use the
  ngspice of `asic-tools` for them; ngspice for Windows cannot load them.
- Only SKY130 has files for IRSIM.

## Build and update

```sh
docker build -t open-pdks .
```

The files are copied from [IIC-OSIC-TOOLS](https://github.com/iic-jku/IIC-OSIC-TOOLS), which
adapts the PDKs to open-source tools. For newer PDKs, `docker pull hpretl/iic-osic-tools`,
put the image's new digest in `Dockerfile` (`docker images --digests`), build, and test:

```sh
docker volume create pdks
docker run --rm -v pdks:/out open-pdks
docker run --rm -v pdks:/pdks:ro -v "$PWD/test:/test:ro" asic-tools bash /test/run.sh
docker volume rm pdks
```

## Changes to the files

`fix.sh` changes only lines that name folders of another computer: the Magic setup files, the
Magic device generators and XCircuit's setup file find the PDK from where they are, and the key
bindings of IIC-OSIC-TOOLS are not loaded. The build stops if a new version needs another look.

Windows does not distinguish `sky130_fd_io__sio_clamp_pcap_4x5.mag` from
`..._Pcap_4x5.mag`, so a copy on Windows has only one of these two.

## Publish

The image is built, tested and uploaded from a computer that has IIC-OSIC-TOOLS (17 GB):

```sh
docker login ghcr.io
docker tag open-pdks ghcr.io/galaxygroot/open-pdks:1.0.0
docker push ghcr.io/galaxygroot/open-pdks:1.0.0
```

The same with `latest` in place of the version.

## Licences

The files of this repository are under the MIT licence. Each PDK and library keeps its own licence; see the files in the PDKs and their sources:
[SKY130](https://github.com/google/skywater-pdk), [open_pdks](https://github.com/RTimothyEdwards/open_pdks)
and [IHP-Open-PDK](https://github.com/IHP-GmbH/IHP-Open-PDK).
