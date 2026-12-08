package classes;

import haxe.Constraints.Function;
import openfl.events.Event;
import flash.media.Sound;
import flash.net.URLRequest;
import flixel.FlxG;

class NewlyCachedSound extends Sound {
    /**
        Creates a sound instance of a file that is NOT already cached in the application's directory.
        
        **Note**: Might configure this for general use later.
        
        @param path Relative/absolute path to the file 
        @param onLoad Listener callback to execute on load.
        @returns The loaded sound instance.

        
    **/
    public var isLoaded:Bool = false;
    override public function new(path:String, onLoad:Null<Function>) {
        // 1. Create a request pointing to the absolute or relative path
        var request = new URLRequest(path);
        // 2. Initialize a native OpenFL sound
        super(request);
        // 3. Load the external file and play it when ready (already done in super())
        this.addEventListener(Event.COMPLETE, (e) -> {
            if (onLoad != null) onLoad();
            this.isLoaded = true;
        });
    }
}