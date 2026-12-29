unit TextResource;

interface

const
    VERSION_STRING = 'Volume Deskbar 1.1.2';
    COPYRIGHT_STRING = 'Copyright (C) Takashi Ishio, 2005-2009, All Rights Reserved.';

    MENU_STRINGS: array [0..4] of array [0..1] of string = (
      ('&Settings ...', '設定(&S) ...'),
      ('&Mute', 'ミュート(&M)'),
      ('Open &Volume Control ...', 'ボリュームコントロールを開く(&V) ...'),
      ('Open &Audio Property ...', 'オーディオのプロパティの調整(&A) ...'),
      ('Re&fresh', '最新の状態に更新')
    );
    MENU_COUNT = 4;

    CONFIG_STRINGS: array [0..45] of array [0..1] of string = (
      ('Appearance', '表示'),
      ('Color of Sound Volume', '音量の表示色'),
      ('Color of Background', '音量の背景色'),
      ('Color of Frame', '枠の表示色'),
      ('Minimum Width (Length) of Deskbar', 'ツールバーの最小の幅（長さ）'),
      ('Control Target', '設定の対象'),
      ('Master Volume', '全体の音量'),
      ('WAVE', 'WAVE 音量'),
      ('Master and WAVE', '全体とWAVEの連動'),
      ('Beep after the volume is changed.', '音量変更時に確認音を鳴らす'),
      ('Double-clicking switches Mute status.', 'ダブルクリックでミュートの ON/OFF'),
      ('Language of User Interface', '言語の選択 (Language)'),
      ('English', 'English'),
      ('Japanese', '日本語'),
      ('OK', 'OK'),
      ('Cancel', 'Cancel'),
      ('Volume changed by mouse wheel', 'マウスホイールでの音量変化量'),
      ('Target Device', 'デバイス選択'),
      ('Default Device', '既定のデバイス'),
      ('Volume Control', '音量の制御'),
      ('Orientation of Deskbar', '音量バーの向き'),
      ('Same as Taskbar', 'タスクバーに合わせる'),
      ('Always Horizontal', '常に水平方向'),
      ('Single-clicking does not change volume.', '１回クリックだけでは音量を変更しない'),
      ('Mouse Operation','マウス操作'),
      ('Target', '対象'),
      ('Show current volume in popup hint.', 'ポップアップで音量を表示する'),
      ('Show the toolbar without frame.', '枠を表示しない'),
      ('Enable wheel without click. (Hook all mouse operation.)', 'クリックなしでホイールを有効にする（フックを使用する）'),
      ('Hotkey', 'ホットキー'),
      ('Hotkey', 'ホットキーの設定'),
      ('Enable Hotkeys', 'ホットキーを有効にする'),
      ('Volume changed by hotkey', 'キー操作１回で変化する音量'),
      ('Volume Up Key', '音量増加キー'),
      ('Volume Down Key', '音量減少キー'),
      ('Color', '色の設定'),
      ('Gradation (Right Side Color)', 'グラデーション有効（右端の色）'),
      ('Height (Thickness) of Deskbar', 'ツールバーの高さ（太さ）'),
      ('Height (Thickness) of Frame', '枠線の太さ'),
      ('Color', '色の設定'),
      ('Length and Thickness', 'ツールバーの長さと太さ'),
      ('Appearance Options', '表示のオプション'),
      ('Language', '言語'),
      ('Use Transparent Background', '背景を透明にする'),
      ('Use Transparent Frame', '枠を透明にする'),
      ('Mute Key', 'ミュート切替キー')
      );

    PAGE_COLOR = 0;
    PAGE_APPEARANCE = 1;
    PAGE_VOLUME = 2;
    PAGE_HOTKEY = 3;
    PAGE_LANGUAGE = 4;

    IDX_CONFIG_APPEARANCE_PAGE = 0;
    IDX_CONFIG_VOLUME_BAR_COLOR = 1;
    IDX_CONFIG_VOLUME_BACK_COLOR = 2;
    IDX_CONFIG_VOLUME_FRAME_COLOR = 3;
    IDX_CONFIG_MINIMUM_WIDTH = 4;
    IDX_CONFIG_TARGET = 5;
    IDX_CONFIG_MASTER_VOLUME = 6;
    IDX_CONFIG_WAVE = 7;
    IDX_CONFIG_BOTH = 8;
    IDX_CONFIG_BEEP = 9;
    IDX_CONFIG_MUTE = 10;
    IDX_CONFIG_LANGUAGE = 11;
    IDX_CONFIG_ENGLISH = 12;
    IDX_CONFIG_JAPANESE = 13;
    IDX_CONFIG_OK = 14;
    IDX_CONFIG_CANCEL = 15;
    IDX_CONFIG_WHEEL = 16;
    IDX_CONFIG_TARGET_DEVICE = 17;
    IDX_CONFIG_TARGET_DEVICE_DEFAULT = 18;
    IDX_CONFIG_CONTROL_PAGE = 19;
    IDX_CONFIG_ORIENTATION = 20;
    IDX_CONFIG_ORIENTATION_ITEM0 = 21;
    IDX_CONFIG_ORIENTATION_ITEM1 = 22;
    IDX_CONFIG_IGNORE_SINGLE_CLICK = 23;
    IDX_CONFIG_MOUSE_OPERATION_GROUP_BOX = 24;
    IDX_CONFIG_TARGET_GROUP_BOX = 25;
    IDX_CONFIG_POPUP_HINT = 26;
    IDX_CONFIG_SHOW_WITHOUT_FRAME = 27;
    IDX_CONFIG_MOUSE_HOOK = 28;
    IDX_CONFIG_HOTKEY_PAGE = 29;
    IDX_CONFIG_HOTKEY_GROUPBOX = 30;
    IDX_CONFIG_ENABLE_HOTKEY = 31;
    IDX_CONFIG_HOTKEY_CHANGE = 32;
    IDX_CONFIG_HOTKEY_UP = 33;
    IDX_CONFIG_HOTKEY_DOWN = 34;
    IDX_CONFIG_COLOR_AND_SIZE = 35;
    IDX_CONFIG_GRADATION = 36;
    IDX_CONFIG_DESKBAR_HEIGHT = 37;
    IDX_CONFIG_FRAME_HEIGHT = 38;
    IDX_CONFIG_COLOR_GROUP = 39;
    IDX_CONFIG_SIZE_GROUP = 40;
    IDX_CONFIG_APPEARANCE_GROUP = 41;
    IDX_CONFIG_LANGUAGE_GROUP = 42;
    IDX_CONFIG_TRANSPARENT_BACKGROUND = 43;
    IDX_CONFIG_TRANSPARENT_FRAME = 44;
    IDX_CONFIG_HOTKEY_MUTE = 45;

implementation

end.
