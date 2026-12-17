# Laetus Black for C/C++: VS Code's colours with its inconsistencies fixed (one rule set shared with
# SystemVerilog), rainbow brackets, and the semantic layer in laetus.awk.


define-command -hidden laetus-cpp-rules -params 1 %{
    # Strings: escapes like \n and \" are orange
    remove-highlighter "shared/%arg{1}/string"
    add-highlighter "shared/%arg{1}/string" region %{(?<!')(?<!'\\)"} %{(?<!\\)(?:\\\\)*"} group
    add-highlighter "shared/%arg{1}/string/" fill string
    add-highlighter "shared/%arg{1}/string/" regex %{\\(?:[abfnrtv0'"\\?]|x[0-9a-fA-F]{1,2}|[0-7]{1,3})} 0:value

    # #if 0 blocks are shown as normal code, like VS Code
    remove-highlighter "shared/%arg{1}/disabled"
    # Kakoune 2024+ gives "#define"/"#if" lines their own region; fold them back into the macro rules below
    try %{ remove-highlighter "shared/%arg{1}/ifdef" }

    # Preprocessor lines: white body, red directive, yellow include path, green macro names, orange numbers and parameters
    add-highlighter "shared/%arg{1}/macro/" fill variable
    add-highlighter "shared/%arg{1}/macro/" regex %{^\h*(#\h*\w+)} 1:meta
    add-highlighter "shared/%arg{1}/macro/" regex %{^\h*#\h*include\h+(\S+)} 1:module
    add-highlighter "shared/%arg{1}/macro/" regex %{^\h*#\h*(?:define|undef|ifdef|ifndef)\h+(\w+)} 1:function
    add-highlighter "shared/%arg{1}/macro/" regex %{^\h*#\h*pragma\h+(\w+)} 1:function
    add-highlighter "shared/%arg{1}/macro/" regex %{^\h*#\h*define\h+\w+\((\w+)} 1:value
    add-highlighter "shared/%arg{1}/macro/" regex %{\b\d+\b} 0:value
    add-highlighter "shared/%arg{1}/macro/" regex %{[-+*/%^|&!=~]} 0:operator
    add-highlighter "shared/%arg{1}/macro/" regex %{/\*[^\n]*?\*/} 0:comment

    # Operators
    add-highlighter "shared/%arg{1}/code/laetus_op" regex %{-(?!>)|[+*/%^|&!=~]|(?<=\h)(?:<<=?|>>=?|<=?|>=?)(?=\h)} 0:operator
    add-highlighter "shared/%arg{1}/code/laetus_ternary" regex %{(\?)[^:;\n]*(:)} 1:operator 2:operator

    # Magenta keywords
    add-highlighter "shared/%arg{1}/code/laetus_storage" regex %{\b(?:public|private|protected):(?!:)|\b(?:class|struct|enum|union|template|typename|namespace|public|private|protected|auto)\b} 0:type

    # Type-like names: CamelCase, single capitals (template params), members ending in _, this, std containers
    add-highlighter "shared/%arg{1}/code/laetus_camel" regex %{\b[A-Z][a-z]\w*\b|\b[TUVK]\b|\b[A-Z](?=>)|\b[A-Za-z]\w*_\b|\bthis\b|\bstd::\K(?:vector|map|set|unordered_map|unordered_set|array|pair|tuple|unique_ptr|shared_ptr|function|optional|variant|span|basic_string)\b} 0:laetus_class

    # Type names in declarations: "std::string data(", "const path& p)". Keywords are consumed first so they are left alone.
    add-highlighter "shared/%arg{1}/code/laetus_class" regex %{\b(?:return|else|throw|new|delete|goto|case|co_return|using|typedef|namespace|class|struct|enum|union|template|typename|public|private|protected|friend|virtual|explicit|concept|static|const|constexpr|inline|extern|volatile|unsigned|signed|auto|void|int|char|short|long|float|double|bool|wchar_t|do)\b|\b([A-Za-z_]\w*)[&*]*\h+[&*]*[A-Za-z_]\w*\h*[(=;,)\[]} 1:laetus_class
    # Function names (calls and definitions). Keywords are consumed first so they keep their own colour.
    add-highlighter "shared/%arg{1}/code/laetus_fn" regex %{\b(?:if|for|while|switch|return|sizeof|alignof|alignas|static_cast|dynamic_cast|reinterpret_cast|const_cast|static_assert|catch|throw|decltype|noexcept|typeid|new|delete|else|do|case|and|or|not|defined|requires|int|char|bool|float|double|void|long|short|unsigned|signed|auto)\b|\b([A-Za-z_]\w*)\h*(?=\()} 1:function
    add-highlighter "shared/%arg{1}/code/laetus_operator_kw" regex %{\boperator\b\h*(?:[-+*/%^&|~!=<>]+|\(\)|\[\])?} 0:function
    # Library classes stay blue even when called like functions: std::runtime_error("x"), new Widget()
    add-highlighter "shared/%arg{1}/code/laetus_stdclass" regex %{\bstd::\K(?:string|string_view|wstring|runtime_error|logic_error|exception|invalid_argument|out_of_range|domain_error|length_error|overflow_error|underflow_error|range_error|system_error|bad_alloc|ostream|istream|iostream|ofstream|ifstream|fstream|stringstream|ostringstream|istringstream|thread|jthread|mutex|atomic|deque|list|forward_list|queue|stack|priority_queue|bitset|any|initializer_list)\b} 0:laetus_class
    add-highlighter "shared/%arg{1}/code/laetus_new" regex %{\bnew\h+([A-Za-z_]\w*)} 1:laetus_class
    # typedef names like std::size_t and uint8_t are blue (built-in wchar_t and friends stay magenta)
    add-highlighter "shared/%arg{1}/code/laetus_typedef_t" regex %{\b(?:wchar_t|char8_t|char16_t|char32_t)\b|\b([A-Za-z_]\w*_t)\b} 1:laetus_class
    # Stream manipulators (std::endl, std::hex, ...) are functions, so they are green like any function
    add-highlighter "shared/%arg{1}/code/laetus_manip" regex %{\bstd::\K(?:endl|flush|ends|ws|hex|dec|oct|boolalpha|noboolalpha|showbase|noshowbase|showpoint|noshowpoint|showpos|noshowpos|uppercase|nouppercase|fixed|scientific|hexfloat|defaultfloat|left|right|internal|unitbuf|nounitbuf|skipws|noskipws)\b} 0:function
    # Destructor tilde is part of the function name
    add-highlighter "shared/%arg{1}/code/laetus_dtor" regex %{(~)[A-Za-z_]\w*\h*\(} 1:function
    # Template calls like std::make_unique<T>(...)
    add-highlighter "shared/%arg{1}/code/laetus_tcall" regex %{\b(?:(?:static|dynamic|reinterpret|const)_cast|([a-z_]\w*))<[^<>;()\n]*>\(} 1:function
    # Character literals are strings in VS Code, with orange escapes
    add-highlighter "shared/%arg{1}/code/laetus_char" regex %{'(?:\\.|[^'\\])'} 0:string
    add-highlighter "shared/%arg{1}/code/laetus_char_esc" regex %{'(\\.)'} 1:value

    # A concept is a named type, so it is blue where defined and where used
    add-highlighter "shared/%arg{1}/code/laetus_concept" regex %{\bconcept\h+\K\w+} 0:laetus_class
    add-highlighter "shared/%arg{1}/code/laetus_constraint" regex %{[<,]\h*([A-Z]\w*)\h+[A-Z]\w*\h*[,>=]} 1:laetus_class
}


hook global ModuleLoaded c-family %{
    laetus-cpp-rules c
    laetus-cpp-rules cpp
}

# ---- rainbow brackets and the C/C++ semantic layer (laetus.awk) ----
# laetus.awk re-reads the buffer when you stop typing and colours what plain regexes cannot:
# bracket depth, parameters, members, enumerators, lambda captures, stream and smart-pointer operators.
declare-option -hidden range-specs laetus_ranges
declare-option -hidden str laetus_tmp
declare-option -hidden int laetus_ts 0

define-command -hidden laetus-refresh %{
    evaluate-commands %sh{
        # skip huge buffers (the scan is synchronous)
        if [ "$kak_timestamp" != "$kak_opt_laetus_ts" ] && [ "$kak_buf_line_count" -le 5000 ]; then echo laetus-run; fi
    }
}

define-command -hidden laetus-run %{
    set-option window laetus_ts %val{timestamp}
    evaluate-commands -no-hooks -draft %{ write -force %opt{laetus_tmp} }
    # keep this layer on top of the language highlighters
    try %{ remove-highlighter window/laetus }
    add-highlighter window/laetus ranges laetus_ranges
    evaluate-commands %sh{
        sv=0; [ "$kak_opt_filetype" = systemverilog ] && sv=1
        LC_ALL=C awk -v sv=$sv -f "$kak_config/laetus.awk" "$kak_opt_laetus_tmp"
    }
}

define-command -hidden laetus-enable-window %{
    set-option window laetus_tmp %sh{ mktemp "${TMPDIR:-/tmp}/kak-laetus.XXXXXX" }
    set-option window laetus_ts 0
    hook -group laetus window NormalIdle .* laetus-refresh
    hook -group laetus window InsertIdle .* laetus-refresh
    hook -once -group laetus window WinDisplay .* laetus-refresh
    hook -once -always -group laetus window WinClose .* %{ nop %sh{ rm -f "$kak_opt_laetus_tmp" } }
    hook -once -always -group laetus window WinSetOption filetype=.* %{
        remove-hooks window laetus
        try %{ remove-highlighter window/laetus }
        nop %sh{ rm -f "$kak_opt_laetus_tmp" }
    }
}

hook global WinSetOption filetype=(c|cpp|systemverilog) laetus-enable-window
