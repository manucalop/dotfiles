o.window("^chrome-web\\.whatsapp\\.com__-Default$", { workspace = "1 silent" })
o.window("^google-chrome$", { workspace = "2 silent" })
o.window("^(chrome-open\\.spotify\\.com__-Default|[Ss]potify)$", { workspace = "name:Music silent" })

hl.workspace_rule({ workspace = "9", monitor = "desc:LG Electronics LG HDR 4K" })
