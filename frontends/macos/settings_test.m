/*
 * settings_test: every pane of the Settings window is laid out cleanly; what applies
 * at once does; changes that wait for the window restart once when it closes;
 * and the controls still work when it is opened again.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#import "SettingsWindow.h"
#import "settings/SettingsChecks.h"

#include <string.h>

static void test(BOOL window, NSString *config, NSString *data, NSString *folder)
{
    arcsession_paths paths;
    memset(&paths, 0, sizeof paths);
    paths.config_dir = config.fileSystemRepresentation;
    paths.data_dir = data.fileSystemRepresentation;
    paths.fujinet_lib = "";
    arcsession *session = arcsession_new(&paths);
    check(session != NULL, @"a session");
    if (!session) return;

    __block int restarts = 0, displays = 0;
    ArcSettingsWindow *settings = [[ArcSettingsWindow alloc] initWithSession:session];
    settings.onRestart = ^{ restarts++; };
    settings.onDisplay = ^{ displays++; };

    checkPanes(settings, window, folder, @"arcadia");
    if (window) {
        [settings showPane:@"Display"];
        check(choose(settings.pane, @"Square pixels") && displays == 1 &&
              arcsession_get_int(session, "aspect", 0) == 1, @"the aspect ratio applies at once");
        arcsession_set_int(session, "smooth", 1);
        [settings refreshDisplay];
        check(toggle(settings.pane, @"Smooth scaling") && arcsession_get_int(session, "smooth", 1) == 0,
              @"the pane followed the View menu");
        [settings showPane:@"Machine"];
        check(choose(settings.pane, @(arc_machine_name(ARC_MACHINE_ARCADIA + 1))) && shows(settings.pane, @"PAL clone: 4.433 MHz / 5, 50 Hz, 312 lines. Not verified against MAME."),
              @"the PAL clone says what it is");
        [settings.window close];
        check(restarts == 1, @"which waited for the window to close");
        restarts = 0;
        [settings.window close];
        check(restarts == 0, @"what applies at once restarts nothing");

        [settings showPane:@"FujiNet"];
        check(toggle(settings.pane, @"Use external FujiNet") && restarts == 0,
              @"nothing restarts while the window is open");
        [settings.window close];
        check(restarts == 1, @"closing restarts once");
        [settings showPane:@"Input"];
        check(toggle(settings.pane, @"Analog sticks steer the disc") && arcsession_get_int(session, "analog_joystick", 1) == 0,
              @"the Input pane works after the window was closed");
        [settings.window close];
        check(restarts == 1, @"closing with nothing to apply restarts nothing");
    }
    arcsession_free(session);
}

int main(int argc, const char *argv[])
{
    return settingsTestMain(argc, argv, test);
}
