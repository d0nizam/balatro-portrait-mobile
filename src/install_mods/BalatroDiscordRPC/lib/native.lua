-- FFI wrapper for libbalatro_discord_rpc.so.
-- This module deliberately degrades gracefully when the native payload has not
-- been packaged yet (for example, while testing the Lua mod by itself).
local function diag(message)
    local text = '[DIAG] ' .. tostring(message)
    if type(sendErrorMessage) == 'function' then
        pcall(sendErrorMessage, text, 'BalatroDiscordRPC')
    else
        print('[BalatroDiscordRPC] ' .. text)
    end
end

local ffi_ok, ffi = pcall(require, 'ffi')
if not ffi_ok then
    diag('LuaJIT FFI UNAVAILABLE: ' .. tostring(ffi))
    return {
        ensure = function() return false, 'LuaJIT FFI is unavailable on this build.' end,
        update = function() return false end,
        run_callbacks = function() end,
        clear = function() end,
        shutdown = function() end,
        get_error = function() return 'LuaJIT FFI is unavailable on this build.' end
    }
end

diag('LuaJIT FFI AVAILABLE')

local cdef_ok, cdef_error = pcall(ffi.cdef, [[
    int bdrpc_init(const char *application_id);
    int bdrpc_update(const char *activity_name, const char *details, const char *state, long long start_time_seconds,
                     const char *large_image, const char *large_text, const char *small_image, const char *small_text);
    void bdrpc_run_callbacks(void);
    void bdrpc_clear(void);
    void bdrpc_shutdown(void);
    const char *bdrpc_last_error(void);
]])
if not cdef_ok then
    return {
        ensure = function() return false, tostring(cdef_error) end,
        update = function() return false end,
        run_callbacks = function() end,
        clear = function() end,
        shutdown = function() end,
        get_error = function() return tostring(cdef_error) end
    }
end

local M = {
    lib = nil,
    loaded = false,
    ready = false,
    application_id = nil,
    last_error = nil,
    warned = false
}

local function log(message)
    if type(sendErrorMessage) == 'function' then
        pcall(sendErrorMessage, tostring(message), 'BalatroDiscordRPC')
    elseif type(print) == 'function' then
        print('[BalatroDiscordRPC] ' .. tostring(message))
    end
end

local function read_error(lib)
    local ok, ptr = pcall(function() return lib.bdrpc_last_error() end)
    if ok and ptr ~= nil then
        local ok_string, value = pcall(ffi.string, ptr)
        if ok_string and value ~= '' then return value end
    end
    return nil
end

function M.ensure(application_id)
    application_id = tostring(application_id or ''):match('^%s*(.-)%s*$')
    if application_id == '' or not application_id:match('^%d+$') or #application_id < 16 or #application_id > 22 then
        -- If the user replaces a working ID with invalid text, do not leave
        -- the previous Discord activity running in the background.
        if M.ready and M.lib then pcall(M.lib.bdrpc_shutdown) end
        M.ready = false
        M.application_id = nil
        M.last_error = 'Въведи валиден Discord Application ID.'
        return false, M.last_error
    end

    if M.ready and M.application_id == application_id then return true end

    if not M.loaded then
        local ok, lib_or_error = pcall(ffi.load, 'balatro_discord_rpc')
        if not ok then
            M.last_error = tostring(lib_or_error)
            if not M.warned then
                log('Native Discord bridge не е намерен: ' .. M.last_error)
                M.warned = true
            end
            return false, M.last_error
        end
        M.lib = lib_or_error
        M.loaded = true
        diag('Native library LOADED successfully')
    end

    if M.ready and M.lib then pcall(M.lib.bdrpc_shutdown) end

    local ok, result = pcall(function() return M.lib.bdrpc_init(application_id) end)
    if not ok or result == 0 then
        M.ready = false
        M.last_error = ok and (read_error(M.lib) or 'SDK initialization failed') or tostring(result)
        log('Discord SDK не можа да се инициализира: ' .. M.last_error)
        return false, M.last_error
    end

    M.application_id = application_id
    M.ready = true
    M.last_error = nil
    log('Discord Rich Presence е инициализиран.')
    return true
end

function M.update(activity_name, details, state, start_time_seconds, large_image, large_text, small_image, small_text)
    if not M.ready or not M.lib then return false end
    local ok, result = pcall(function()
        return M.lib.bdrpc_update(
            tostring(activity_name or 'Balatro'),
            tostring(details or ''),
            tostring(state or ''),
            tonumber(start_time_seconds) or 0,
            tostring(large_image or ''),
            tostring(large_text or ''),
            tostring(small_image or ''),
            tostring(small_text or '')
        )
    end)
    if not ok then
        M.last_error = tostring(result)
        return false, M.last_error
    end
    if result == 0 then
        M.last_error = read_error(M.lib) or 'Rich Presence update was rejected'
        return false, M.last_error
    end
    M.last_error = nil
    return true
end

function M.run_callbacks()
    if M.ready and M.lib then pcall(M.lib.bdrpc_run_callbacks) end
end

function M.clear()
    if M.ready and M.lib then pcall(M.lib.bdrpc_clear) end
end

function M.shutdown()
    if M.ready and M.lib then pcall(M.lib.bdrpc_shutdown) end
    M.ready = false
    M.application_id = nil
end

function M.get_error()
    if M.ready and M.lib then
        M.last_error = read_error(M.lib)
    end
    return M.last_error
end

return M
