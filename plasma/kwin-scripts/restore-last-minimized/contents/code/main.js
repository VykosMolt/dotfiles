const minimizedStack = [];

function forgetWindow(window) {
    for (let i = minimizedStack.length - 1; i >= 0; --i) {
        if (minimizedStack[i] === window) {
            minimizedStack.splice(i, 1);
        }
    }
}

function watchWindow(window) {
    if (!window || window.specialWindow) {
        return;
    }

    window.minimizedChanged.connect(function () {
        forgetWindow(window);

        if (window.minimized) {
            minimizedStack.push(window);
        }
    });
}

const existing = workspace.stackingOrder;

for (let i = 0; i < existing.length; ++i) {
    const window = existing[i];

    watchWindow(window);

    if (window && !window.specialWindow && window.minimized) {
        minimizedStack.push(window);
    }
}

workspace.windowAdded.connect(function (window) {
    watchWindow(window);
});

workspace.windowRemoved.connect(function (window) {
    forgetWindow(window);
});


registerShortcut(
    "MinimalWindowMinimize",
    "Minimize Active Window",
    "Meta+Shift+Down",
    function () {
        const window = workspace.activeWindow;

        if (!window || window.specialWindow || !window.minimizable) {
            return;
        }

        window.minimized = true;
    }
);


registerShortcut(
    "RestoreLastMinimizedWindow",
    "Restore Last Minimized Window",
    "Meta+Shift+Up",
    function () {
        while (minimizedStack.length > 0) {
            const window = minimizedStack.pop();

            if (!window || window.specialWindow || !window.minimized) {
                continue;
            }

            window.minimized = false;
            workspace.activeWindow = window;
            return;
        }
    }
);


registerShortcut(
    "MinimalWindowFullscreen",
    "Toggle Active Window Fullscreen",
    "Meta+F",
    function () {
        const window = workspace.activeWindow;

        if (!window || window.specialWindow) {
            return;
        }

        if (!window.fullScreen && !window.fullScreenable) {
            return;
        }

        window.fullScreen = !window.fullScreen;
    }
);

// === PLASMA TASK MANAGER BRIDGE BEGIN ===

function activateTaskManagerEntry(number) {
    callDBus(
        "org.kde.kglobalaccel",
        "/component/plasmashell",
        "org.kde.kglobalaccel.Component",
        "invokeShortcut",
        "activate task manager entry " + number
    );
}

for (let i = 1; i <= 9; ++i) {
    registerShortcut(
        "PlasmaTaskEntry" + i,
        "Activate Plasma Task Manager Entry " + i,
        "Meta+" + i,
        function () {
            activateTaskManagerEntry(i);
        }
    );
}

// === PLASMA TASK MANAGER BRIDGE END ===
