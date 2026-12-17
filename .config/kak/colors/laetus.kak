# Laetus Black (10F) for Kakoune. Background is left as 'default' so it inherits Alacritty's #0A0A0A.

# syntax
face global value         rgb:FFAB40
face global type          rgb:E040FB
face global variable      rgb:F8F8F0
face global module        rgb:FFFF00
face global function      rgb:B2FF59
face global string        rgb:FFFF00
face global keyword       rgb:FF5252
face global operator      rgb:FF5252
face global attribute     rgb:FF5252
face global comment       rgb:6C6C6C
face global documentation comment
face global meta          rgb:FF5252
face global builtin       rgb:B2FF59+b

# extra faces used by zz-laetus.kak
face global laetus_class  rgb:40C4FF
face global laetus_directive rgb:FFFF00
face global rainbow1      rgb:FFD700
face global rainbow2      rgb:DA70D6
face global rainbow3      rgb:179FFF
face global laetus_plain rgb:F8F8F0
face global laetus_bad_bracket rgb:FF1212

# text and selections
face global Default                rgb:F8F8F0,default
face global PrimarySelection       rgb:F8F8F0,rgb:20546C+fg
face global SecondarySelection     rgb:F8F8F0,rgb:173A4A+fg
face global PrimaryCursor          rgb:0A0A0A,rgb:F8F8F0+fg
face global SecondaryCursor        rgb:0A0A0A,rgb:40C4FF+fg
face global PrimaryCursorEol       rgb:0A0A0A,rgb:B2FF59+fg
face global SecondaryCursorEol     rgb:0A0A0A,rgb:FFAB40+fg
face global LineNumbers            rgb:3B3B3B,default
face global LineNumberCursor       rgb:F8F8F0,default+b
face global LineNumbersWrapped     rgb:3B3B3B,default+i
face global MatchingChar           default,rgb:3B3B3B+b
face global Whitespace             rgb:3B3B3B,default+f
face global BufferPadding          rgb:3B3B3B,default

# menus, info, status
face global MenuForeground         rgb:0A0A0A,rgb:40C4FF
face global MenuBackground         rgb:F8F8F0,rgb:1E1E1E
face global MenuInfo               rgb:6C6C6C,rgb:1E1E1E
face global Information            rgb:F8F8F0,rgb:1E1E1E
face global Error                  rgb:F8F8F0,rgb:FF5252
face global DiagnosticError        rgb:FF5252
face global DiagnosticWarning      rgb:FFAB40
face global StatusLine             rgb:F8F8F0,rgb:1E1E1E
face global StatusLineMode         rgb:FFAB40,rgb:1E1E1E
face global StatusLineInfo         rgb:40C4FF,rgb:1E1E1E
face global StatusLineValue        rgb:B2FF59,rgb:1E1E1E
face global StatusCursor           rgb:0A0A0A,rgb:F8F8F0
face global Prompt                 rgb:B2FF59,rgb:1E1E1E
