/*
 * ArcSettingsWindow -- the Settings window: Machine, Display, Audio, Input and
 * FujiNet. See SettingsWindow.m, and settings/ for what every machine shares.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#pragma once

#import "settings/SettingsPanes.h"

#include "arcsession.h"

@interface ArcSettingsWindow : FujiSettingsPanes
- (instancetype)initWithSession:(arcsession *)session;
@end
