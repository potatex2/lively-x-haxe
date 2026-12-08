import WallpaperState.Embed;
import flixel.graphics.frames.FlxAtlasFrames;
import classes.NewlyCachedSound;
import flixel.util.FlxColor;
import openfl.events.MouseEvent;
import flixel.util.FlxStringUtil;
import openfl.text.TextField;
import openfl.system.Capabilities;
import openfl.events.Event;
import lime.app.Application;
import haxe.Json; // parser
#if html5
import js.Browser;
#elseif sys
import sys.io.Process;
import sys.FileSystem;
import classes.psych.Discord.DiscordClient as PsychDiscord;
#end
import flixel.FlxState;
import flixel.FlxSprite as Img;
import flixel.FlxG;
import flixel.util.FlxTimer;
import flixel.FlxCamera as HUD;
import flixel.math.FlxMath;
import classes.FlxDynamics;
import flixel.tweens.*;
import flixel.text.FlxText;
#if cpp
@:cppFileCode('#include <windows.h>')
// Might work in conjunction with winuser.h in the future.
#end

class FakerState extends FlxState {
    public var RD:String = "bulkAssets/";
    public static var camHUD:HUD;
    public static var camGUI:HUD;

    var realTime:FlxText;
    public static var music:NewlyCachedSound;
    public static var crochetTimer:FlxTimer;
    static var afkTime:Int = 0;

    static var shutdownWarn:Img;
    static var shutDown:FlxAnimButton;

    static var updateNote:FlxAnimButton;
    static var afkNote:TextField;
    static var silly:FlxText;
    static var ticktock:haxe.Timer;

    // =)
    static var faker:Img;

    // Both
    public static var Selection:String;
    static var Note:String;

    public static var instance:FakerState;

    // Load config preferences before wallpaper application runs with default values.
    private var SaveDefaults:Dynamic = {

    }
    public static function loadConfig(save:flixel.util.FlxSave) {
        Sys.println("   \x1b[1;33mSaveData\x1b[0m | You don't need to load a save. \x1b[31mNothing can save you, anyway. =]\x1b[0m");
    }
    
    public static var backendRPC:{details:String, state:String};
    static function Preload() {
        backendRPC = Json.parse(Assets.getText("bulkAssets/config.json")).backend.idleRPC;
        PsychDiscord.changePresence(backendRPC.details, backendRPC.state);

        Main.e.run();
    }

    var bgImg:Img;
    var atlasFrames:FlxAtlasFrames;
    var bg:FlxAtlasFrames;
    override function create() {
        Preload();
        // For substate use
        instance = this;

        #if sys
        Application.current.window.y += 10;
        #end

        super.create();
        Application.current.window.focus();

        camHUD = new HUD();
        FlxG.cameras.add(camHUD, false);
        camHUD.bgColor.alpha = 0; // Yes. It. Does.

        camGUI = new HUD();
        FlxG.cameras.add(camGUI, false);
        camGUI.bgColor.alpha = 0; // Yes. It. Does.

        // Music components
        
        music = InitMusic();

        // target stuff...
        var TargetWidth:Float = jsOrWin(FlxG.width /2, FlxG.width - 10);
        var TargetHeight:Float = jsOrWin(FlxG.height * 0.7, FlxG.height - 22);
        var TargetAlignment:String = jsOrWin("center", "right");
        var TargetSize:Int = jsOrWin(25, 15);
        realTime = new FlxText(TargetWidth, TargetHeight, 400, "Current Time: ", 25);
        realTime.alignment = TargetAlignment;
        realTime.x -= realTime.fieldWidth #if js / 2 #end;
        realTime.alpha = 1e-3;
        realTime.setFormat("PhantomMuff 1.5", TargetSize, 0xff8aff86, TargetAlignment);
        add(realTime);
        realTime.cameras = [camHUD];
        FlxTween.tween(realTime, {alpha: 1}, 1.4, {ease: FlxEase.sineInOut});

        ticktock = new haxe.Timer(1000);

        bg = FlxAtlasFrames.fromSparrow(Embed("fake/staticBACKGROUND2.png"), Embed("fake/staticBACKGROUND2.xml"));
        bgImg = new Img().setFrames(bg, true);
        add(bgImg);
        bgImg.useFramePixels = true; // not redundant.
        bgImg.animation.addByPrefix("stat", "menuSTATICNEW", 24, true); //kms
        bgImg.animation.play("stat", true);
        bgImg.alpha = 0.001;
        FlxTween.tween(bgImg, {alpha: 0.4}, 1.2);
        bgImg.scale.set(2.5,2.5);
        bgImg.screenCenter(X);

        atlasFrames = FlxAtlasFrames.fromSparrow(Embed("fake/FakerSky.png"), Embed("fake/FakerSky.xml"));
        faker = new Img().setFrames(atlasFrames, true);
        add(faker);
        faker.useFramePixels = true; // not redundant.
        faker.animation.addByIndices("empty", "Down", [4, 5, 6, 7], "", 16, true); //kms
        faker.animation.play("empty", true);
        faker.alpha = 0.001;
        FlxTween.tween(faker, {alpha: 0.3}, 1.2);
        faker.scale.set(0.7,0.7);
        faker.screenCenter(X);

        #if js
        RunAFK();

        var afkNote = new FlxText(FlxG.width / 2, FlxG.height * 0.3, 600, "Note: " + Note, 20);
        afkNote.alpha = 0.001;
        afkNote.setFormat("PhantomMuff 1.5", 20, 0x98ffd381, "center");
        afkNote.x -= afkNote.fieldWidth / 2;
        add(afkNote);
        afkNote.cameras = [camHUD];
        FlxTween.tween(afkNote, {alpha: 1}, 1.4, {ease: FlxEase.sineInOut});
        #end

        silly = new FlxText(FlxG.width /2, jsOrWin(realTime.y + 60, FlxG.height * 0.3), 400, "Time since AFK: ", 20);
        silly.alignment = "center";
        silly.x -= silly.fieldWidth / 2;
        silly.alpha = 0.001;
        silly.setFormat("PhantomMuff 1.5", 30, 0xff00ade2, "center");
        add(silly);
        silly.cameras = [camHUD];
        FlxTween.tween(silly, {alpha: 1}, 1.4, {ease: FlxEase.sineInOut});

        // Windows-based elements only.
        #if sys
        FlxG.mouse.useSystemCursor = true;

        afkNote = new openfl.text.TextField();
		afkNote.x = Capabilities.screenResolutionX / 2 - afkNote.width / 2;
		afkNote.y = Capabilities.screenResolutionY / 10 + 30;
        
		afkNote.selectable = false;
        afkNote.type = openfl.text.TextFieldType.DYNAMIC;
		afkNote.defaultTextFormat = new openfl.text.TextFormat("PhantomMuff 1.5", 40, 0xff00ff2a);
		afkNote.autoSize = CENTER;
		afkNote.multiline = true;
		afkNote.text = "lorem ipsum";
        openfl.Lib.current.addChild(afkNote);

        updateNote = new FlxAnimButton("Update AFK", FlxG.width / 4, 0, Embed("reload.png"));
        updateNote.init_X = FlxG.width / 2 - updateNote.width / 2;
        //updateNote.init_Y = -65;
        add(updateNote);
        updateNote.cameras = [camGUI];
        var noteProps:{afkNote:String, color:String};
        updateNote.setCallbacks(
            () -> {
                FlxTween.cancelTweensOf(updateNote);
                FlxG.sound.play("bulkAssets/sound/clickOut.ogg");
                var hasOneDrive:Bool = FileSystem.exists(Sys.getEnv("ONEDRIVECONSUMER") + '\\Desktop\\AFKNote.px2');
                noteProps = cast Json.parse(sys.io.File.getContent(Sys.getEnv(hasOneDrive ? "ONEDRIVECONSUMER" : "USERPROFILE") + '\\Desktop\\AFKNote.px2'));
                afkNote.text = noteProps.afkNote;
                afkNote.textColor = FlxColor.fromString(noteProps?.color ?? "0xff00ff2a");
                updateNote.scale.x = 1;
                updateNote.scale.y = 1;
                onTabOut();
            },
            () -> {
                FlxTween.cancelTweensOf(updateNote);
                FlxG.sound.play("bulkAssets/sound/clickIn.ogg");
                updateNote.scale.x -= 0.2;
                updateNote.scale.y -= 0.2;
            },
            () -> {
                FlxTween.cancelTweensOf(updateNote, ["scale.x", "scale.y"]);
                FlxTween.tween(updateNote, {"scale.x": 0.9, "scale.y": 0.9, y: updateNote.y - 10}, 0.5, {ease: FlxEase.circOut});
            },
            () -> {
                FlxTween.cancelTweensOf(updateNote, ["scale.x", "scale.y"]);
                FlxTween.tween(updateNote, {"scale.x": 0.8, "scale.y": 0.8, y: updateNote.init_Y}, 0.5, {ease: FlxEase.circOut});
            }
        );

        shutdownWarn = new Img().loadGraphic(Embed("warning.png"));
        shutdownWarn.screenCenter();
        add(shutdownWarn);
        shutdownWarn.alpha = 0;

        shutDown = new FlxAnimButton("Shutdown", 0, 0, Embed("shutdown.png"));
        shutDown.scale.x = 0.7;
        shutDown.scale.y = 0.7;
        shutDown.init_X = FlxG.width - shutDown.width / 2 - 100;
        //shutDown.init_Y = FlxG.height - shutDown.height - 10;
        add(shutDown);
        shutDown.cameras = [camGUI];
        var safety:Int = 0;
        var time = new FlxTimer();
        time.onComplete = (_) -> safety = 0;
        shutDown.setCallbacks(
            () -> {
                shutDown.scale.x = 0.7;
                shutDown.scale.y = 0.7;
                FlxTween.cancelTweensOf(shutdownWarn);
                shutdownWarn.alpha = 1;
                FlxTween.tween(shutdownWarn, {alpha: 0}, 1, {ease: FlxEase.expoOut});
                // WARNING!!
                time.reset(1);
                FlxTween.cancelTweensOf(shutDown);
                safety++;
                FlxG.sound.play('bulkAssets/sound/shutdown$safety.ogg', 0.7);
                if (safety == 3)
                    Type.createInstance(Process, ["shutdown /p"]);
            },
            () -> {
                FlxTween.cancelTweensOf(shutDown);
                FlxG.sound.play("bulkAssets/sound/clickIn.ogg");
                shutDown.scale.x -= 0.2;
                shutDown.scale.y -= 0.2;
            },
            () -> {
                FlxTween.cancelTweensOf(shutDown, ["scale.x", "scale.y"]);
                FlxTween.tween(shutDown, {"scale.x": 0.8, "scale.y": 0.8}, 0.5, {ease: FlxEase.circOut});
            },
            () -> {
                FlxTween.cancelTweensOf(shutDown, ["scale.x", "scale.y"]);
                FlxTween.tween(shutDown, {"scale.x": 0.7, "scale.y": 0.7}, 0.5, {ease: FlxEase.circOut});
            }
        );

        classes.WindowsTransparency.enableTransparency();
        #end
    }

    static function RunAFK() {
        #if sys afkTime = 0; #end
        ticktock = new haxe.Timer(1000);
        ticktock.run = () -> {
            afkTime++;
            silly.text = "Time since AFK: " + FlxStringUtil.formatTime(afkTime);
        }
    }

    #if sys
    // Focus Handlers
    public static function onTabOut() {
        ticktock.stop();
        RunAFK();
        silly.visible = true;
        tabbedOut = true;
        afkNote.visible = true;

    }
    // Focus Handlers end
    #end

    static var boopWay:Bool = true;
    static var camBeat:Int;
    static var secondsTotal:Float;

    var timestuff:String;
    var aawur:Int;
    var AmPm:String;
    var Hour12:Int;
    static var delayy:Bool = false;
    static var tabbedOut:Bool = false;
    override function update(elapsed:Float) {
        if (!tabbedOut) {
            if (FlxG.mouse.getPosition().y >= FlxG.height - 3) {
                onTabOut();
            }
        } else {
            silly.y = FlxG.height * 0.15 + afkNote.height;
        }
        timestuff = Date.now().toString();
        aawur = Std.parseInt(timestuff.substring(timestuff.substring(11,12) == "0" ? 12 : 11, 13));
        AmPm = (aawur <= 11 ? " AM" : " PM");
        Hour12 = ((aawur == 0 || aawur == 12) ? 12 : Std.parseInt(timestuff.substring(11,13)) % 12);
        realTime.text = "Current Time: " + Hour12 + timestuff.substr(13) + AmPm #if js + " MST" #end;
        super.update(elapsed);
        for (cb in updateArray) cb();

    }
    static var lastIcon:String;
    public static var defaultIcon:String = Embed("bozo.png");

    static var updateArray:Array<haxe.Constraints.Function> = [];
    public static inline function bindToUpdate(callback:haxe.Constraints.Function) {
        updateArray.push((?args) -> callback(args));
    }

    public static function InitMusic():NewlyCachedSound {
        return new NewlyCachedSound(Embed('fake/broken-reflection.ogg'), function() {
            FlxG.sound.music = new FlxSound().loadEmbedded(Embed('fake/broken-reflection.ogg'), true, false, () -> camBeat = 0);
            FlxG.sound.music.play();
            FlxG.sound.music.volume = 0;
            FlxTween.tween(FlxG.sound.music, {volume: 0.6}, 1.7);
        });
    } 
}

inline function jsOrWin(jsVal:Dynamic, winVal:Dynamic):Dynamic {
    return #if js jsVal #elseif cpp winVal #end;
}
inline function Embed(path:String):String {
    return 'bulkAssets/embed/$path';
}