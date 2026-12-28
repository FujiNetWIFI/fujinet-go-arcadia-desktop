/*
 * ArcSettingsWindow -- see SettingsWindow.h.
 *
 * Same keys and defaults as the other frontends' Preferences, so a machine
 * configured in one comes up the same in another. The analog stick, the
 * picture and the volume apply at once; the machine and the host options
 * power-cycle the console when the window closes.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#import "SettingsWindow.h"

#import "help/HelpWindow.h"

FUJI_SETTINGS_STORE(store, arcsession);
FUJI_SETTINGS_PADS(pads, arcsession);

@implementation ArcSettingsWindow {
    arcsession *_session;
    NSGridRow *_machineNote;
}

+ (NSArray<NSString *> *)paneNames
{
    return @[ @"Machine", @"Display", @"Audio", @"Input", @"FujiNet" ];
}

- (instancetype)initWithSession:(arcsession *)session
{
    self = [super initWithSession:session store:&store pads:&pads];
    if (!self) return nil;
    _session = session;
    return self;
}

- (NSButton *)helpButton { return ArcHelpButton(nil); }
- (void)setHelpContext:(NSString *)context
{
    /* one Help topic covers both */
    if ([context isEqual:@"prefs/Audio"]) context = @"prefs/Display";
    ArcSetHelpContext(self.window, context);
}

- (void)set:(NSString *)key value:(int)value
{
    if ([key isEqual:@"analog_joystick"]) {
        arcsession_set_analog(_session, value);
        arcsession_set_int(_session, "analog_joystick", value);
        return;
    }
    if ([key isEqual:@"volume"]) {
        arcsession_set_volume(_session, value);
        return;
    }
    [super set:key value:value];
    if ([key isEqual:@"machine"]) [self refreshMachine];
}

/* The PAL clone is the app's model of the Hanimex/Leisure-Vision class; MAME
 * has no such machine to check it against. */
- (void)refreshMachine
{
    [FujiSettingsForm setNote:_machineNote text:
        arc_machine_is_pal([self get:@"machine" fallback:ARC_MACHINE_ARCADIA])
            ? @"PAL clone: 4.433 MHz / 5, 50 Hz, 312 lines. Not verified against MAME."
            : @"NTSC: 3.58 MHz / 4, 60 Hz. The console has no BIOS to import."];
    [self fitWindow];
}

- (NSView *)buildMachinePane
{
    FujiSettingsForm *form = [self form];
    [form addLabel:@"Console" control:[self popUp:FujiSettingsCountedNames(arc_machine_name, ARC_MACHINE_COUNT)
                                              key:@"machine" fallback:ARC_MACHINE_ARCADIA]];
    _machineNote = [form addNote:@""];
    [form beginGroup];
    [form addNote:@"Applies with a power cycle when this window closes."];
    return form;
}

- (NSView *)buildDisplayPane
{
    FujiSettingsForm *form = [self form];
    [self addAspects:@[ @"TV (4:3)", @"Square pixels" ] key:@"aspect" smooth:@"smooth" into:form];
    [form addNote:@"These apply at once."];
    return form;
}

- (NSView *)buildAudioPane
{
    FujiSettingsForm *form = [self form];
    [self addVolumeInto:form];
    [form addNote:@"Applies at once."];
    [form beginGroup];
    [form addLabel:nil control:[self box:@"Enable audio" key:@"enable_audio" fallback:1]];
    [form addNote:@"Applies with a power cycle when this window closes."];
    return form;
}

- (NSView *)buildInputPane
{
    FujiSettingsForm *form = [self form];
    [form addLabel:nil control:[self box:@"Analog sticks steer the disc" key:@"analog_joystick" fallback:1]];
    [self addPads:@[ @"Automatic", @"Player 1", @"Player 2" ] label:@"Plays as" into:form];
    [form addNote:@"These apply at once."];
    [form beginGroup];
    [form addLabel:nil control:[self box:@"Enable gamepads" key:@"enable_gamepad" fallback:1]];
    [form addNote:@"Applies with a power cycle when this window closes."];
    [form beginGroup];
    [form addNote:@"Keys and gamepad buttons are mapped in the Controllers window."];
    return form;
}

- (NSView *)buildFujiNetPane
{
    FujiSettingsForm *form = [self form];
    [form addLabel:nil control:[self box:@"Enable FujiNet" key:@"enable_fujinet" fallback:1]];
    [form beginGroup];
    [self addExternal:@"127.0.0.1:11522" into:form];
    [form addNote:@"Where the other FujiNet listens: its [BOIP] port."];
    [form beginGroup];
    [form addNote:@"These apply with a power cycle when this window closes."];
    [form beginGroup];
    [self addWebUIInto:form];
    return form;
}

- (NSView *)buildPane:(NSString *)name
{
    if ([name isEqual:@"Machine"]) return [self buildMachinePane];
    if ([name isEqual:@"Display"]) return [self buildDisplayPane];
    if ([name isEqual:@"Audio"]) return [self buildAudioPane];
    if ([name isEqual:@"Input"]) return [self buildInputPane];
    return [self buildFujiNetPane];
}

- (void)panesBuilt
{
    [super panesBuilt];
    [self refreshMachine];
}
@end
