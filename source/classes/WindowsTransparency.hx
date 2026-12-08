package classes;

import flixel.FlxG;
import openfl.Lib;

#if cpp
@:cppFileCode('#include <windows.h>')
@:buildXml('
<target id="haxe">
    <lib name="user32.lib" />
</target>
')
#end

class WindowsTransparency
{
    #if cpp

    public static function enableTransparency():Void
    {
        FlxG.camera.bgColor = 0xFF000000;

        untyped __cpp__('
            HWND hwnd = GetActiveWindow();
            LONG exStyle = GetWindowLongA(hwnd, GWL_EXSTYLE);
            SetWindowLongA(hwnd, GWL_EXSTYLE, exStyle | WS_EX_LAYERED);
            SetLayeredWindowAttributes(hwnd, 0x2B2B2B, 0, LWA_COLORKEY);
        ');
        
        //Lib.application.window.borderless = true;
    }
    /* REFERENCE FOR GRAY BACKGROUND FIX:
        https://www.google.com/search?q=how+does+window+transparency+work+for+windows+11+%28code+snippet+example%3A+untyped+__cpp__%28%27+HWND+hwnd+%3D+GetActiveWindow%28%29%3B+LONG+exStyle+%3D+GetWindowLongA%28hwnd%2C+GWL_EXSTYLE%29%3B+SetWindowLongA%28hwnd%2C+GWL_EXSTYLE%2C+exStyle+%7C+WS_EX_LAYERED%29%3B+SetLayeredWindowAttributes%28hwnd%2C+0x2B2B2B%2C+0%2C+LWA_COLORKEY%29%3B+%27%29%3B%29&sca_esv=c93706609ce27ad4&biw=1679&bih=757&sxsrf=AKL5yDizMyirP1tWslTFXWMVHu80UYy5nQ%3A1796615134262&ei=3isWa468D-bO0PEPgYHG8A8&uact=5&oq=how+does+window+transparency+work+for+windows+11+%28code+snippet+example%3A+untyped+__cpp__%28%27+HWND+hwnd+%3D+GetActiveWindow%28%29%3B+LONG+exStyle+%3D+GetWindowLongA%28hwnd%2C+GWL_EXSTYLE%29%3B+SetWindowLongA%28hwnd%2C+GWL_EXSTYLE%2C+exStyle+%7C+WS_EX_LAYERED%29%3B+SetLayeredWindowAttributes%28hwnd%2C+0x2B2B2B%2C+0%2C+LWA_COLORKEY%29%3B+%27%29%3B%29&gs_lp=Egxnd3Mtd2l6LXNlcnAiqAJob3cgZG9lcyB3aW5kb3cgdHJhbnNwYXJlbmN5IHdvcmsgZm9yIHdpbmRvd3MgMTEgKGNvZGUgc25pcHBldCBleGFtcGxlOiB1bnR5cGVkIF9fY3BwX18oJyBIV05EIGh3bmQgPSBHZXRBY3RpdmVXaW5kb3coKTsgTE9ORyBleFN0eWxlID0gR2V0V2luZG93TG9uZ0EoaHduZCwgR1dMX0VYU1RZTEUpOyBTZXRXaW5kb3dMb25nQShod25kLCBHV0xfRVhTVFlMRSwgZXhTdHlsZSB8IFdTX0VYX0xBWUVSRUQpOyBTZXRMYXllcmVkV2luZG93QXR0cmlidXRlcyhod25kLCAweDJCMkIyQiwgMCwgTFdBX0NPTE9SS0VZKTsgJyk7KUgAUABYAHAAeAGQAQCYAQCgAQCqAQC4AQPIAQD4AQGYAgCgAgCYAwCSBwCgBwCyBwC4BwDCBwDIBwCACAE&sclient=gws-wiz-serp
    */

    /**
    public static function disableTransparency():Void
    {
        FlxG.camera.bgColor = 0xFF100000;

        untyped __cpp__('
            HWND hwnd = GetActiveWindow();
            LONG exStyle = GetWindowLongA(hwnd, GWL_EXSTYLE);
            SetWindowLongA(hwnd, GWL_EXSTYLE, exStyle & ~WS_EX_LAYERED);
        ');

        //Lib.application.window.borderless = false;
    }
    **/

    #end
}