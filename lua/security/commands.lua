-- Native zero-dependency Cybersecurity & Systems helper commands for Neovim
-- Provides:
--   :SecHash          - SHA-256 & MD5 hashes of current file (DFIR)
--   :SecEntropy       - Shannon entropy (bits/byte) to detect packed/encrypted binaries (RE/DFIR)
--   :SecBinInfo       - Binary triage (file, readelf, checksec) into scratch split (RE)
--   :SecStrings       - Extract printable strings from current file into scratch split (RE/Misc)
--   :SecAuditSinks    - Workspace dangerous-sink scan into Quickfix list (CVE/AppSec audit)
--   :SecJwtDecode     - Decode JWT header & payload into JSON scratch split (Web Security)
--   :SecBase64Encode  - Base64 encode line/selection in-place (Web/Misc)
--   :SecBase64Decode  - Base64/Base64URL decode line/selection in-place (Web/Misc)
--   :SecUrlEncode     - URL-encode line/selection in-place (Web Security)
--   :SecUrlDecode     - URL-decode line/selection in-place (Web Security)
--   :SecBuildAsan     - Compile C/C++ with -fsanitize=address,undefined (Systems/RE)

local M = {}

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function base64_encode(data)
  return (
    (data:gsub(".", function(x)
      local r, b = "", x:byte()
      for i = 8, 1, -1 do
        r = r .. (b % 2 ^ i - b % 2 ^ (i - 1) > 0 and "1" or "0")
      end
      return r
    end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(x)
      if #x < 6 then
        return ""
      end
      local c = 0
      for i = 1, 6 do
        c = c + (x:sub(i, i) == "1" and 2 ^ (6 - i) or 0)
      end
      return B64_CHARS:sub(c + 1, c + 1)
    end) .. ({ "", "==", "=" })[#data % 3 + 1]
  )
end

local function base64_decode(data)
  local normalized = data:gsub("%s+", ""):gsub("-", "+"):gsub("_", "/")
  local rem = #normalized % 4
  if rem == 2 then
    normalized = normalized .. "=="
  elseif rem == 3 then
    normalized = normalized .. "="
  end
  normalized = normalized:gsub("[^" .. B64_CHARS .. "=]", "")
  return (
    normalized:gsub(".", function(x)
      if x == "=" then
        return ""
      end
      local r, f = "", (B64_CHARS:find(x, 1, true) - 1)
      for i = 6, 1, -1 do
        r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0")
      end
      return r
    end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
      if #x ~= 8 then
        return ""
      end
      local c = 0
      for i = 1, 8 do
        c = c + (x:sub(i, i) == "1" and 2 ^ (8 - i) or 0)
      end
      return string.char(c)
    end)
  )
end

local function url_encode(str)
  return (
    str:gsub("([^%w%-_%.~])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
  )
end

local function url_decode(str)
  return (
    str:gsub("+", " "):gsub("%%(%x%x)", function(hex)
      return string.char(tonumber(hex, 16))
    end)
  )
end

local function get_range_text(opts)
  if opts.range == 0 then
    local line = vim.api.nvim_get_current_line()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    return line, row, row
  end
  local lines = vim.api.nvim_buf_get_lines(0, opts.line1 - 1, opts.line2, false)
  return table.concat(lines, "\n"), opts.line1, opts.line2
end

local function open_scratch(title, lines, ft)
  vim.cmd("botright split")
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(0, buf)
  vim.api.nvim_buf_set_name(buf, title)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = ft or "sec-preview"
  vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, silent = true })
end

local function pretty_json(raw)
  if vim.fn.executable("jq") == 1 then
    local out = vim.fn.system({ "jq", "." }, raw)
    if vim.v.shell_error == 0 then
      return vim.split(vim.trim(out), "\n", { plain = true })
    end
  end
  if vim.fn.executable("python3") == 1 then
    local out = vim.fn.system({ "python3", "-m", "json.tool" }, raw)
    if vim.v.shell_error == 0 then
      return vim.split(vim.trim(out), "\n", { plain = true })
    end
  end
  return { raw }
end

local function require_saved_file(cmd_name)
  local filepath = vim.api.nvim_buf_get_name(0)
  if filepath == "" or vim.fn.filereadable(filepath) == 0 then
    vim.notify(cmd_name .. ": save or open a readable file on disk first.", vim.log.levels.WARN)
    return nil
  end
  return filepath
end

function M.setup()
  -- 1. :SecHash — Compute SHA-256 and MD5 hashes of the current file (DFIR / integrity)
  vim.api.nvim_create_user_command("SecHash", function()
    local filepath = require_saved_file("SecHash")
    if not filepath then
      return
    end

    local results = { "File: " .. filepath }
    if vim.fn.executable("sha256sum") == 1 then
      local sha = vim.trim(vim.fn.system({ "sha256sum", filepath }))
      table.insert(results, "SHA-256: " .. (sha:match("^(%S+)") or sha))
    elseif vim.fn.executable("shasum") == 1 then
      local sha = vim.trim(vim.fn.system({ "shasum", "-a", "256", filepath }))
      table.insert(results, "SHA-256: " .. (sha:match("^(%S+)") or sha))
    end

    if vim.fn.executable("md5sum") == 1 then
      local md5 = vim.trim(vim.fn.system({ "md5sum", filepath }))
      table.insert(results, "MD5:     " .. (md5:match("^(%S+)") or md5))
    end

    vim.notify(table.concat(results, "\n"), vim.log.levels.INFO, { title = "SecHash" })
  end, { desc = "Compute SHA-256 and MD5 hashes of the current file" })

  -- 2. :SecEntropy — Compute Shannon entropy (0.00 - 8.00 bits/byte) in pure Lua (RE / Forensics)
  vim.api.nvim_create_user_command("SecEntropy", function()
    local filepath = require_saved_file("SecEntropy")
    if not filepath then
      return
    end

    local fh = io.open(filepath, "rb")
    if not fh then
      vim.notify("SecEntropy: failed to open file.", vim.log.levels.ERROR)
      return
    end
    local data = fh:read("*a")
    fh:close()

    local total = #data
    if total == 0 then
      vim.notify("SecEntropy: file is empty (0 bytes).", vim.log.levels.WARN)
      return
    end

    local freq = {}
    for i = 1, total do
      local b = data:byte(i)
      freq[b] = (freq[b] or 0) + 1
    end

    local entropy = 0.0
    local log2 = math.log(2)
    for _, count in pairs(freq) do
      local p = count / total
      entropy = entropy - p * (math.log(p) / log2)
    end

    local verdict = "Normal text / uncompressed code"
    if entropy >= 7.2 then
      verdict = "High entropy — likely packed, encrypted, or compressed"
    elseif entropy >= 6.0 then
      verdict = "Moderate-high entropy — compiled binary or mixed data"
    end

    vim.notify(
      string.format("File: %s\nSize: %d bytes\nShannon Entropy: %.4f / 8.0000\nAssessment: %s", filepath, total, entropy, verdict),
      vim.log.levels.INFO,
      { title = "SecEntropy" }
    )
  end, { desc = "Compute Shannon entropy of the current file" })

  -- 3. :SecBinInfo — Quick binary triage (file, readelf, checksec) into scratch split (RE)
  vim.api.nvim_create_user_command("SecBinInfo", function()
    local filepath = require_saved_file("SecBinInfo")
    if not filepath then
      return
    end

    local lines = { "=== Binary Triage: " .. filepath .. " ===", "" }

    local function append_cmd(label, cmd)
      if vim.fn.executable(cmd[1]) == 1 then
        table.insert(lines, "--- " .. label .. " ---")
        local out = vim.fn.system(cmd)
        vim.list_extend(lines, vim.split(vim.trim(out), "\n", { plain = true }))
        table.insert(lines, "")
      end
    end

    append_cmd("file", { "file", "-b", filepath })
    append_cmd("readelf -h (ELF Header)", { "readelf", "-h", filepath })
    append_cmd("checksec", { "checksec", "--file=" .. filepath })

    open_scratch("sec://bininfo", lines, "sec-preview")
  end, { desc = "Inspect binary metadata (file, readelf, checksec)" })

  -- 4. :SecStrings — Extract printable ASCII strings (min len 6) into scratch split (RE / Misc)
  vim.api.nvim_create_user_command("SecStrings", function()
    local filepath = require_saved_file("SecStrings")
    if not filepath then
      return
    end

    local lines = {}
    if vim.fn.executable("strings") == 1 then
      local out = vim.fn.system({ "strings", "-n", "6", filepath })
      lines = vim.split(vim.trim(out), "\n", { plain = true })
    else
      local fh = io.open(filepath, "rb")
      if fh then
        local data = fh:read("*a")
        fh:close()
        for match in data:gmatch("[%g ]%g%g%g%g%g+") do
          table.insert(lines, match)
        end
      end
    end

    if #lines == 0 or (#lines == 1 and lines[1] == "") then
      vim.notify("SecStrings: no printable strings (>= 6 chars) found.", vim.log.levels.INFO)
      return
    end

    open_scratch("sec://strings", lines, "sec-preview")
  end, { desc = "Extract printable ASCII strings (>= 6 chars) from current file" })

  -- 5. :SecAuditSinks — Scan workspace for dangerous security sinks into Quickfix (CVE / AppSec)
  vim.api.nvim_create_user_command("SecAuditSinks", function()
    if vim.fn.executable("rg") == 0 then
      vim.notify("SecAuditSinks: ripgrep (rg) is required.", vim.log.levels.ERROR)
      return
    end

    local pattern = table.concat({
      "\\beval\\(",
      "\\bexec\\(",
      "shell\\s*=\\s*True",
      "pickle\\.loads",
      "yaml\\.load\\(",
      "render_template_string",
      "dangerouslySetInnerHTML",
      "innerHTML\\s*=",
      "child_process\\.exec",
      "\\b(strcpy|strcat|sprintf|gets|memcpy)\\(",
      "\\bsystem\\(",
    }, "|")

    local out = vim.fn.systemlist({
      "rg",
      "--vimgrep",
      "--smart-case",
      "--hidden",
      "--glob",
      "!.git/*",
      "--glob",
      "!node_modules/*",
      "--glob",
      "!.venv/*",
      pattern,
    })

    if #out == 0 then
      vim.notify("SecAuditSinks: no common dangerous sinks matched in workspace.", vim.log.levels.INFO)
      return
    end

    vim.fn.setqflist({}, "r", {
      title = "Security Audit Sinks (" .. #out .. " hits)",
      lines = out,
    })
    vim.cmd("copen")
  end, { desc = "Scan workspace for dangerous security sinks into Quickfix" })

  -- 6. :SecBase64Encode / :SecBase64Decode — In-place Base64 helper (Web / Misc CTF)
  vim.api.nvim_create_user_command("SecBase64Encode", function(opts)
    local text, s_row, e_row = get_range_text(opts)
    local encoded = base64_encode(text)
    vim.api.nvim_buf_set_lines(0, s_row - 1, e_row, false, { encoded })
  end, { range = true, desc = "Base64-encode current line or visual range" })

  vim.api.nvim_create_user_command("SecBase64Decode", function(opts)
    local text, s_row, e_row = get_range_text(opts)
    local decoded = base64_decode(text)
    vim.api.nvim_buf_set_lines(0, s_row - 1, e_row, false, vim.split(decoded, "\n", { plain = true }))
  end, { range = true, desc = "Base64/Base64URL-decode current line or visual range" })

  -- 7. :SecUrlEncode / :SecUrlDecode — In-place URL encoding helper (Web Security)
  vim.api.nvim_create_user_command("SecUrlEncode", function(opts)
    local text, s_row, e_row = get_range_text(opts)
    vim.api.nvim_buf_set_lines(0, s_row - 1, e_row, false, { url_encode(text) })
  end, { range = true, desc = "URL-encode current line or visual range" })

  vim.api.nvim_create_user_command("SecUrlDecode", function(opts)
    local text, s_row, e_row = get_range_text(opts)
    vim.api.nvim_buf_set_lines(0, s_row - 1, e_row, false, vim.split(url_decode(text), "\n", { plain = true }))
  end, { range = true, desc = "URL-decode current line or visual range" })

  -- 8. :SecJwtDecode — Inspect JWT header & payload in a scratch split (Web Security)
  vim.api.nvim_create_user_command("SecJwtDecode", function(opts)
    local token = ""
    if opts.range > 0 then
      token = get_range_text(opts)
    else
      token = vim.fn.expand("<cWORD>")
    end
    token = token:gsub("^['\"`]+", ""):gsub("['\"`,;]+$", "")

    local parts = vim.split(token, ".", { plain = true })
    if #parts < 2 then
      vim.notify("SecJwtDecode: no valid JWT (header.payload.signature) found.", vim.log.levels.WARN)
      return
    end

    local header_raw = base64_decode(parts[1])
    local payload_raw = base64_decode(parts[2])

    local lines = { "// === JWT HEADER ===" }
    vim.list_extend(lines, pretty_json(header_raw))
    table.insert(lines, "")
    table.insert(lines, "// === JWT PAYLOAD ===")
    vim.list_extend(lines, pretty_json(payload_raw))
    table.insert(lines, "")
    table.insert(lines, "// === SIGNATURE (raw Base64URL) ===")
    table.insert(lines, "// " .. (parts[3] or "<none>"))

    open_scratch("jwt://decoded", lines, "jsonc")
  end, { range = true, desc = "Decode JWT header and payload into a scratch buffer" })

  -- 9. :SecBuildAsan — Compile C/C++ with AddressSanitizer + UndefinedBehaviorSanitizer
  vim.api.nvim_create_user_command("SecBuildAsan", function()
    local ft = vim.bo.filetype
    local src = vim.api.nvim_buf_get_name(0)
    if (ft ~= "c" and ft ~= "cpp") or src == "" then
      vim.notify("SecBuildAsan: only works on saved C or C++ files.", vim.log.levels.WARN)
      return
    end

    vim.cmd("write")
    local compiler = ft == "cpp" and "g++" or "gcc"
    if vim.fn.executable(compiler) == 0 then
      compiler = ft == "cpp" and "clang++" or "clang"
    end
    if vim.fn.executable(compiler) == 0 then
      vim.notify("SecBuildAsan: no gcc/clang compiler found in PATH.", vim.log.levels.ERROR)
      return
    end

    local out_bin = vim.fn.fnamemodify(src, ":r") .. "_asan"
    local cmd = {
      compiler,
      "-Wall",
      "-Wextra",
      "-g",
      "-O0",
      "-fsanitize=address,undefined",
      src,
      "-o",
      out_bin,
    }
    local output = vim.fn.system(cmd)
    if vim.v.shell_error ~= 0 then
      vim.notify("ASan build failed:\n" .. output, vim.log.levels.ERROR, { title = "SecBuildAsan" })
    else
      vim.notify("Built successfully: " .. out_bin, vim.log.levels.INFO, { title = "SecBuildAsan" })
    end
  end, { desc = "Compile current C/C++ file with ASan and UBSan" })
end

return M
