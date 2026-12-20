/*
Project: Loam
File: utility.jai
Author: Brock Salmon
Created: 27APR2025
*/

EPSILON32 : float32 : 0.001;
EPSILON64 : float64 : 0.0001;

Invalid_Codepath :: () {
    assert(false, "Invalid Codepath");
}

KB :: (value : u64) -> u64 {
    return value * 1024;
}

MB :: (value : u64) -> u64 {
    return KB(value * 1024);
}

GB :: (value : u64) -> u64 {
    return MB(value * 1024);
}

invert_bool :: (value : *bool) {
    value.* = !value.*;
}

to_size_string :: (value : u64) -> string {
    if value > GB(1) {
	floatValue := cast(float) value / cast(float) GB(1);
	return tprint("% GB", formatFloat(floatValue, 1, 2));
    } else if value > MB(1) {
	floatValue := cast(float) value / cast(float) MB(1);
	return tprint("% MB", formatFloat(floatValue, 1, 2));
    } else if value > KB(1) {
	floatValue := cast(float) value / cast(float) KB(1);
	return tprint("% KB", formatFloat(floatValue, 1, 2));
    } else {
	return tprint("% bytes", value);
    }
}

make_vector4 :: (c : [4] float) -> Vector4 {
    return .{ c[0], c[1], c[2], c[3] };
}

make_quaternion :: (c : [4] float) -> Quaternion {
    return .{ c[0], c[1], c[2], c[3] };
}

abs_to_u64 :: (value : s64) -> u64 {
    if value >= 0 then return cast(u64) value;
    else return cast(u64) (value * -1);
}

round_to :: (value : $T, $type : Type) -> type #modify {
    return T == float64 || T == float32;
}{
    return cast(type) (value + 0.5);
}

round_up_to_multiple :: (value : $T, multi : T) -> T {
    if multi == 0 then return value;
    remainder := value % multi;
    if remainder == 0 then return value;
    return value + multi - remainder;
}

to_radians :: (degrees : float) -> float {
    return degrees * (TAU / 360.0);
}

to_degrees :: (radians : float) -> float {
    return radians * (360.0 / TAU);
}

is_in_array :: (value : $T, array : [] T) -> bool, s64 {
    for array { if it == value then return true, it_index; }
    return false, -1;
}

are_array_contents_same :: (a : [] $T, b : [] T) -> bool {
    if a.count != b.count then return false;
    for 0 .. a.count-1 {
	if a[it] != b[it] then return false;
    }

    return true;
}

array_add_unique :: (array : *[..] $T, value : T) {
    if !is_in_array(value, array.*) {
	array_add(array, value);
    }
}

from_array_cstr :: (cstr : [] u8) -> string {
    result := cast(string) cstr;
    result.count = find_index_from_left(result, "\0");
    return result;
}

seconds_to_nanoseconds :: (seconds : u64) -> u64 {
    return seconds * 1_000_000_000;
}

vector4_to_u32 :: (vec : Vector4) -> u32 {
    r := clamp(round_to(vec.x * 255.0, u32), 0, U8_MAX);
    g := clamp(round_to(vec.y * 255.0, u32), 0, U8_MAX);
    b := clamp(round_to(vec.z * 255.0, u32), 0, U8_MAX);
    a := clamp(round_to(vec.w * 255.0, u32), 0, U8_MAX);
    result : u32 = a << 24 | r << 16 | g << 8 | b;
    return result;
}

u32_to_vector4 :: (val : u32) -> Vector4 {
    a := cast(float32) (val >> 24 & 0xFF);
    r := cast(float32) (val >> 16 & 0xFF);
    g := cast(float32) (val >> 8 & 0xFF);
    b := cast(float32) (val & 0xFF);
    result := Vector4.{ r / 255.0, g / 255.0, b / 255.0, a / 255.0 };
    return result;
}

get_ram_usage :: () -> u64 {
    #if OS == .WINDOWS {
	info : WindowsE.PROCESS_MEMORY_COUNTERS;
	WindowsE.GetProcessMemoryInfo(WindowsE.GetCurrentProcess(), *info, size_of(WindowsE.PROCESS_MEMORY_COUNTERS));
	return info.WorkingSetSize;
    } else #if OS == .ANDROID {
	// NOTE: Doing stupid stuff to get RAM usage without the NDK because that was an entire mess
	/*
	usageKB : u64;
	file := fopen("/proc/self/status", "r");
	if file {
	    line : [256] u8;
	    
	    strncmp :: (a : *u8, b : *u8, count : s64) -> s64 {
		for 0 .. count-1 {
		    aChar := a[it];
		    bChar := b[it];
		    if aChar < bChar then return -1;
		    if aChar > bChar then return 1;
		}

		return 0;
	    }
	    while fgets(line.data, line.count, file) {
		if strncmp(line.data, "VmRSS:", 6) == 0 {
		    sscanf(line.data + 6, "%lu", *usageKB);
		    break;
		}
	    }
	}

	fclose(file);
	return KB(usageKB);
*/
return 0;
    }

    return 0;
}

get_window_handle_from_sdl :: () -> $T #modify {
    #if OS == .WINDOWS then T = Windows.HWND;
    else #if OS == .LINUX then T = X11.Window;
    else #if OS == .ANDROID then T = *void;
    else return false;

    return true;
} {
    windowProps := SDL.get_window_properties(loam.window);
    
    #if OS == .WINDOWS {
	windowPointer := SDL.get_pointer_property(windowProps, SDL.PROP_WINDOW_WIN32_HWND_POINTER, null);
    } else #if OS == .LINUX {
	windowPointer := SDL.get_pointer_property(windowProps, SDL.PROP_WINDOW_X11_DISPLAY_POINTER, null);
    } else #if OS == .ANDROID {
	windowPointer := SDL.get_pointer_property(windowProps, SDL.PROP_WINDOW_ANDROID_WINDOW_POINTER, null);
    }

    return cast(T) windowPointer;
}

// TODO: Make sure SDL gets the refresh rate on Android before deleting this code
/*
get_refresh_rate :: () -> u32 {
    #if OS == .WINDOWS {
	monitor := Windows.MonitorFromWindow(window, Windows.MONITOR_DEFAULTTONEAREST);
	info : WindowsE.MONITORINFOEXA;
	info.cbSize = size_of(WindowsE.MONITORINFOEXA);
	if WindowsE.GetMonitorInfoA(monitor, *info) {
	    deviceMode : WindowsE.DEVMODEA;
	    deviceMode.dmSize = size_of(WindowsE.DEVMODEA);
	    if WindowsE.EnumDisplaySettingsA(info.szDevice.data, WindowsE.ENUM_CURRENT_SETTINGS, *deviceMode) {
		return deviceMode.dmDisplayFrequency;
	    }
	}
    } else #if OS == .ANDROID {
	env : *JNIEnv;
	android_app.activity.vm.*.GetEnv(android_app.activity.vm, cast(**void) *env, JNI_VERSION_1_6);
	if android_app.activity.vm.*.AttachCurrentThread(android_app.activity.vm, *env, null) == 0 {
	    activityClass := env.*.GetObjectClass(env, android_app.activity.clazz);
	    getWindowManager := env.*.GetMethodID(env, activityClass, "getWindowManager".data, "()Landroid/view/WindowManager;".data);
	    windowManager := env.*.CallObjectMethod(env, android_app.activity.clazz, getWindowManager);
	    
	    wmClass := env.*.GetObjectClass(env, windowManager);
	    getDefaultDisplay := env.*.GetMethodID(env, wmClass, "getDefaultDisplay".data, "()Landroid/view/Display;".data);
	    display := env.*.CallObjectMethod(env, windowManager, getDefaultDisplay);

	    displayClass := env.*.GetObjectClass(env, display);
	    getRefreshRate := env.*.GetMethodID(env, displayClass, "getRefreshRate".data, "()F".data);
	    refreshRate := env.*.CallFloatMethod(env, display, getRefreshRate);

            android_app.activity.vm.*.DetachCurrentThread(android_app.activity.vm);
	    if refreshRate > 0 then return cast(u32) (refreshRate + 0.5);
	}
    }

    return 60; // Fallback value
}
*/
