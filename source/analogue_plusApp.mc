import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class analogue_plusApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new analogue_plusView() ];
    }

}

function getApp() as analogue_plusApp {
    return Application.getApp() as analogue_plusApp;
}