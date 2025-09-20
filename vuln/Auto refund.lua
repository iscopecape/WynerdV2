local cloneFunction = clonefunc or clonefunction
local setThreadIdentity = set_thread_identity or setthreadcaps or setthreadidentity

getrenv().MarketplaceService = cloneref(game:GetService("MarketplaceService"))
getgenv().AutoRefundSystem = getgenv().AutoRefundSystem or true

local function attemptRefund(assetId)
    local marketplaceService = game:GetService("MarketplaceService")
    task.wait(0.2) 
    local success, err = pcall(function()
        marketplaceService:SignalPromptPurchaseFinished(game.Players.LocalPlayer, tonumber(assetId), false)
    end)
    warn("Refund attempt:", assetId, "Success:", success, "Error:", err)
end

local function refundViaHookMetaMethod(assetId)
    local old
    old = hookmetamethod(game, "__index", function(a, b)
        if b == "PromptPurchaseRequestedV2" then
            coroutine.wrap(function()
                local success, err = pcall(function()
                    attemptRefund(assetId)
                end)
                warn("HookMetaMethod refund executed for", assetId, "Success:", success, "Error:", err)
            end)()
        end
        return old(a, b)
    end)
end

local function refundViaHookFunction(assetId)
    hookfunction(game:GetService("MarketplaceService").PromptPurchaseRequestedV2, function(...)
        coroutine.wrap(function()
            local success, err = pcall(function()
                attemptRefund(assetId)
            end)
            warn("HookFunction refund executed for", assetId, "Success:", success, "Error:", err)
        end)()
    end)
end

local function refundViaNewProxy(assetId)
    local proxy = newproxy(true)
    local mt = getmetatable(proxy)
    mt.__index = function()
        coroutine.wrap(function()
            local success, err = pcall(function()
                attemptRefund(assetId)
            end)
            warn("NewProxy refund executed for", assetId, "Success:", success, "Error:", err)
        end)()
    end
end

local function refundViaSetMetatable(assetId)
    local mt = {}
    setmetatable(mt, {
        __index = function()
            coroutine.wrap(function()
                local success, err = pcall(function()
                    attemptRefund(assetId)
                end)
                warn("SetMetatable refund executed for", assetId, "Success:", success, "Error:", err)
            end)()
        end
    })
end

local function refundViaGetMetatable(assetId)
    local mt = getrawmetatable(game)
    setreadonly(mt, false)
    local oldIndex = mt.__index
    mt.__index = function(t, k)
        if k == "PromptPurchaseRequestedV2" then
            coroutine.wrap(function()
                local success, err = pcall(function()
                    attemptRefund(assetId)
                end)
                warn("GetMetatable refund executed for", assetId, "Success:", success, "Error:", err)
            end)()
        end
        return oldIndex(t, k)
    end
    setreadonly(mt, true)
end

local function refundViaSelect(assetId)
    local function fakeRefund(...)
        local args = {...}
        if select(2, unpack(args)) == assetId then
            coroutine.wrap(function()
                local success, err = pcall(function()
                    attemptRefund(assetId)
                end)
                warn("Select refund executed for", assetId, "Success:", success, "Error:", err)
            end)()
        end
    end
    game:GetService("MarketplaceService").PromptPurchaseRequestedV2:Connect(fakeRefund)
end

local function refundViaDebug(assetId)
    debug.sethook(function()
        coroutine.wrap(function()
            local success, err = pcall(function()
                attemptRefund(assetId)
            end)
            warn("Debug Hook refund executed for", assetId, "Success:", success, "Error:", err)
        end)()
    end, "c")
end

local function refundViaTracing(assetId)
    debug.traceback(function()
        coroutine.wrap(function()
            local success, err = pcall(function()
                attemptRefund(assetId)
            end)
            warn("Traceback refund executed for", assetId, "Success:", success, "Error:", err)
        end)()
    end)
end

getgenv().stealth_call = function(script)
    if not getgenv().AutoRefundSystem then return end
    getrenv()._set = cloneFunction(setThreadIdentity)
    task.spawn(function()
        getrenv()._set(7)
        task.wait(0.1)
        local success, err = pcall(function()
            loadstring(script)()
        end)
        warn("Stealth Call Execution:", "Success:", success, "Error:", err)
        if success then
            local check = Instance.new("LocalScript")
            check.Parent = Visit
        end
    end)
end

getgenv().promptPurchaseRefund = getrenv().MarketplaceService.PromptPurchaseRequestedV2:Connect(function(...)
    if not getgenv().AutoRefundSystem then return end
    local args = { ... }
    local assetId = args[2]
    task.spawn(function()
        refundViaHookMetaMethod(assetId)
        refundViaHookFunction(assetId)
        refundViaNewProxy(assetId)
        refundViaSetMetatable(assetId)
        refundViaGetMetatable(assetId)
        refundViaSelect(assetId)
        refundViaDebug(assetId)
        refundViaTracing(assetId)
    end)
end)
