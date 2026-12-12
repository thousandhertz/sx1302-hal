const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const upstream = b.dependency("upstream", .{});

    const libtools = b.addLibrary(.{
        .name = "tools",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    libtools.root_module.addIncludePath(upstream.path("libtools/inc"));
    libtools.root_module.addCSourceFiles(.{
        .root = upstream.path("libtools/src"),
        .files = &libtools_sources,
    });
    libtools.installHeadersDirectory(upstream.path("libtools/inc"), "", .{});

    const config_h = b.addConfigHeader(.{
        .style = .blank,
        .include_guard = "_LORAGW_CONFIGURATION_H",
    }, .{
        .LIBLORAGW_VERSION = "2.1.0",
        .DEBUG_AUX = 0,
        .DEBUG_COM = 0,
        .DEBUG_MCU = 0,
        .DEBUG_I2C = 0,
        .DEBUG_REG = 0,
        .DEBUG_HAL = 0,
        .DEBUG_GPS = 0,
        .DEBUG_GPIO = 0,
        .DEBUG_LBT = 0,
        .DEBUG_RAD = 0,
        .DEBUG_CAL = 0,
        .DEBUG_SX1302 = 0,
        .DEBUG_FTIME = 0,
    });

    const libloragw = b.addLibrary(.{
        .name = "loragw",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    libloragw.root_module.addConfigHeader(config_h);
    libloragw.root_module.addIncludePath(upstream.path("libloragw/inc"));
    libloragw.root_module.addCSourceFiles(.{
        .root = upstream.path("libloragw/src"),
        .files = &libloragw_sources,
    });
    libloragw.root_module.linkLibrary(libtools);
    libloragw.installConfigHeader(config_h);
    libloragw.installHeadersDirectory(upstream.path("libloragw/inc"), "", .{});
    b.installArtifact(libloragw);
}

const libtools_sources = [_][]const u8{
    "base64.c",
    "parson.c",
    "tinymt32.c",
};

const libloragw_sources = [_][]const u8{
    "loragw_spi.c",
    "loragw_usb.c",
    "loragw_com.c",
    "loragw_mcu.c",
    "loragw_i2c.c",
    "sx125x_spi.c",
    "sx125x_com.c",
    "sx1250_spi.c",
    "sx1250_usb.c",
    "sx1250_com.c",
    "sx1261_spi.c",
    "sx1261_usb.c",
    "sx1261_com.c",
    "loragw_aux.c",
    "loragw_reg.c",
    "loragw_sx1250.c",
    "loragw_sx1261.c",
    "loragw_sx125x.c",
    "loragw_sx1302.c",
    "loragw_cal.c",
    "loragw_debug.c",
    "loragw_hal.c",
    "loragw_lbt.c",
    "loragw_stts751.c",
    "loragw_gps.c",
    "loragw_sx1302_timestamp.c",
    "loragw_sx1302_rx.c",
    "loragw_ad5338r.c",
};
