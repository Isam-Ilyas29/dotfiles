hook global BufCreate .*\.(sv|svh|v|vh)$ %{
    set-option buffer filetype systemverilog
}

hook global WinSetOption filetype=systemverilog %{
    require-module systemverilog
    add-highlighter window/systemverilog ref systemverilog
    hook -once -always window WinSetOption filetype=.* %{ remove-highlighter window/systemverilog }
}

provide-module systemverilog %§
    add-highlighter shared/systemverilog regions
    add-highlighter shared/systemverilog/code default-region group
    add-highlighter shared/systemverilog/line_comment region '//' '$' fill comment
    add-highlighter shared/systemverilog/block_comment region '/\*' '\*/' fill comment
    add-highlighter shared/systemverilog/string region '"' '(?<!\\)(\\\\)*"' group
    add-highlighter shared/systemverilog/string/ fill string
    add-highlighter shared/systemverilog/string/ regex %{\\.} 0:value
    add-highlighter shared/systemverilog/string/ regex %{%[-0-9.]*[a-zA-Z]} 0:value

    # operators (everything below overrides this)
    add-highlighter shared/systemverilog/code/operator regex %{[-+*/%&|^~!=<>?:@#]+} 0:operator

    add-highlighter shared/systemverilog/code/keyword regex \b(?:module|endmodule|interface|endinterface|package|endpackage|program|endprogram|class|endclass|function|endfunction|task|endtask|generate|endgenerate|begin|end|case|casez|casex|endcase|clocking|endclocking|checker|endchecker|sequence|endsequence|specify|endspecify|primitive|endprimitive|table|endtable|covergroup|endgroup|if|else|for|foreach|while|do|repeat|forever|return|break|continue|assign|deassign|force|release|always|always_ff|always_comb|always_latch|initial|final|posedge|negedge|iff|or|and|not|default|import|export|typedef|enum|struct|union|packed|modport|localparam|unique|unique0|priority|inside|new|null|fork|join|join_any|join_none|wait|disable|automatic|static|const|virtual|extends|implements|assume|cover|restrict|expect)\b 0:keyword
    add-highlighter shared/systemverilog/code/type regex \b(?:logic|wire|reg|bit|byte|shortint|int|longint|integer|time|realtime|real|shortreal|string|chandle|event|void|tri|tri0|tri1|supply0|supply1|signed|unsigned|input|output|inout|parameter|genvar|var|ref)\b 0:type

    add-highlighter shared/systemverilog/code/number regex %{\b\d[\d_]*\b|\b\d[\d_]*\.\d[\d_]*(?:[eE][-+]?\d+)?\b|\b\d+[eE][-+]?\d+\b|\b\d+(?:\.\d+)?[munpf]?s\b|\b\d*'[sS]?[bBoOdDhH][0-9a-fA-F_xXzZ?]+|(?<!\w)'[01xXzZ]\b} 0:value
    add-highlighter shared/systemverilog/code/constant regex %{(?<!`)\b[A-Z][A-Z0-9_]*\b} 0:value

    # function / task names (calls and definitions); keywords are consumed first so they keep their colour
    add-highlighter shared/systemverilog/code/function regex %{\b(?:if|for|foreach|while|repeat|case|casez|casex|return|assert|assume|cover|wait|fork|disable|iff|inside|unique|priority|new|with|and|or|not|logic|bit|int|real|string|byte|input|output|inout|parameter)\b|\b([A-Za-z_]\w*)(?=\()} 1:function
    add-highlighter shared/systemverilog/code/names regex %{\b(?:module|package|interface|program|class|checker)\h+(?:automatic\h+)?(\w+)|\bmodport\h+(\w+)} 1:laetus_class 2:laetus_class

    add-highlighter shared/systemverilog/code/systask regex "\$\w+" 0:builtin

    # a block label's colon is white (like C++ labels)
    add-highlighter shared/systemverilog/code/label_colon regex %{\b(?:begin|end|fork|join|join_any|join_none)\h*(:)} 1:laetus_plain

    systemverilog-laetus-consistent
§


# Same rules as C/C++: built-in types magenta, named types and packages blue,
# directives red, macro names and macro uses green, keywords red, label colons white.
define-command -hidden systemverilog-laetus-consistent %{
    add-highlighter shared/systemverilog/code/laetus_type_t regex \b\w+_t\b 0:laetus_class
    add-highlighter shared/systemverilog/code/laetus_import regex %{\bimport\h+(\w+)} 1:laetus_class
    add-highlighter shared/systemverilog/code/laetus_pkg_scope regex %{\b(\w+)::} 1:laetus_class
    add-highlighter shared/systemverilog/code/laetus_assert regex %{\bassert\b} 0:keyword
    add-highlighter shared/systemverilog/code/laetus_macro_use regex "`(?:define|undef|undefineall|ifdef|ifndef|else|elsif|endif|include|timescale|default_nettype|resetall|pragma|line|celldefine|endcelldefine|begin_keywords|end_keywords|unconnected_drive|nounconnected_drive)\b|(`\w+)" 1:function
    add-highlighter shared/systemverilog/code/laetus_macro_names regex "`(?:define|undef|ifdef|ifndef|elsif)\h+(\w+)" 1:function
    add-highlighter shared/systemverilog/code/laetus_directive regex "`(?:define|undef|undefineall|ifdef|ifndef|else|elsif|endif|include|timescale|default_nettype|resetall|pragma|line|celldefine|endcelldefine|begin_keywords|end_keywords|unconnected_drive|nounconnected_drive)\b" 0:meta
    add-highlighter shared/systemverilog/code/laetus_case_colon regex %{^\h*(?:\w+|'[01xXzZ])(?:\h*,\h*\w+)*\h*(:)(?![:=])} 1:laetus_plain
}
