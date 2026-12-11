-- grid 2.0 that is actually good noWand is also for advancreed peripherals 8.0!!!

redstone.setOutput("top", false)
local invbox = {peripheral.find("inventory_manager")}
local chatbox = peripheral.find("chat_box")

local whitelisted = {}

for i = 1, #invbox do
  local _, owner = invbox[i].getOwner()
  if owner then
    whitelisted[owner] = i
  end
end

local emptyConfirm = ""

function withdraw()
  while true do
    sleep(0.25)
    for index, inv in ipairs(invbox) do
      pcall(function()
        if inv.getOwner() ~= nil then
          inv.importItem("@down", {count=64})
        end
      end)
    end
  end
end

function deposit()
  while true do
    local event, uuid, username, message, isHidden = os.pullEvent("chat")
    local tokens = {}
    for token in message:gmatch("%S+") do
      table.insert(tokens,token:lower())
    end
    print(table.concat(tokens," "))
    if tokens[1] == "grid" and isHidden == true then
      if whitelisted[username] then
        if #tokens > 1 then
          if tokens[2] == "echo" then
            if #tokens > 2 then
              chatbox.sendMessage(table.concat(tokens," ", 3), {player=username, prefix="GRID"})
            else
              chatbox.sendMessage("I need something to echo!", {player=username,prefix="GRID"})
            end
          elseif tokens[2] == "deposit" then
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessage("Cancelling emptying",{player=username, prefix="GRID"})
            end
            local victim = invbox[whitelisted[username]].getItemInHand()
            if victim ~= nil then
              if tokens[3] == "all" then
                invbox[whitelisted[username]].exportItem("@right", {name=victim.name, nbt=victim.nbt, count=2304})
                chatbox.sendMessage("Attempted to deposit all "..victim.displayName, {player=username, prefix="GRID"})
              else
                invbox[whitelisted[username]].exportItem("@right", {name=victim.name, nbt=victim.nbt, count=64})
                chatbox.sendMessage("Attempted to deposit "..victim.displayName, {player=username, prefix="GRID"})
              end
            else
              chatbox.sendMessage(" I need something to deposit!", {player=username, prefix="GRID"})
            end
          elseif tokens[2] == "trash" then
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessage("Cancelling emptying",{player=username, prefix="GRID"})
            end
            local victim = invbox[whitelisted[username]].getItemInHand()
            if victim.name ~= nil then
              if tokens[3] == "all" then
                invbox[whitelisted[username]].exportItem("@top", {name=victim.name, nbt=victim.nbt, count=2304})
                chatbox.sendMessage("Attempted to trash all "..victim.displayName, {player=username, prefix="GRID"})
              else
                invbox[whitelisted[username]].exportItem("@top", {name=victim.name, nbt=victim.nbt, count=64})
                chatbox.sendMessage("Attempted to trash "..victim.displayName, {player=username, prefix="GRID"})
              end
            else
              chatbox.sendMessage(" I need something to trash!", {player=username, prefix="GRID"})
            end
          elseif tokens[2] == "empty" and tokens[3] == "confirm" and emptyConfirm == username then
            chatbox.sendMessage("Emptying...", {player=username, prefix="GRID"})
            redstone.setOutput("back",true)
            sleep(5)
            redstone.setOutput("back",false)
            chatbox.sendMessage("...Trash emptied", {player=username, prefix="GRID"})
            emptyConfirm = ""
          elseif tokens[2] == "empty" then
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessage("Cancelling emptying",{player=username, prefix="GRID"})
            else
              chatbox.sendMessage("Are you sure? Any items will be permanently lost. Use '$grid empty confirm' to proceed",{player=username, prefix="GRID"})
              emptyConfirm = username
            end
          else
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessage("Cancelling emptying",{player=username, prefix="GRID"})
            end
            chatbox.sendMessage("Unknown command. Check your spelling maybe?", {player=username, prefix="GRID"})
          end
        else
          if emptyConfirm == username then
            emptyConfirm = ""
            chatbox.sendMessage("Cancelling emptying",{player=username, prefix="GRID"})
          end
          chatbox.sendMessage("Command required for use (e.g. deposit)", {player=username, prefix="GRID"})
        end
      else

      end
    elseif tokens[1] == "dp" and isHidden == true then
      if emptyConfirm == username then
        emptyConfirm = ""
        chatbox.sendMessage("Cancelling emptying",{player=username, prefix="GRID"})
      end
      if whitelisted[username] then
        local victim = invbox[whitelisted[username]].getItemInHand()
        if victim ~= nil then
          if tokens[2] == "all" then
            invbox[whitelisted[username]].exportItem("@right", {name=victim.name, nbt=victim.nbt, count=2304})
             chatbox.sendMessage("Attempted to deposit all "..victim.displayName, {player=username, prefix="GRID"})
           else
            invbox[whitelisted[username]].exportItem("@right", {name=victim.name, nbt=victim.nbt, count=64})
            chatbox.sendMessage("Attempted to deposit "..victim.displayName, {player=username, prefix="GRID"})
          end
        else
          chatbox.sendMessage("I need something to deposit!", {player=username, prefix="GRID"})
        end
      end
    elseif (tokens[1] == "trash" or tokens[1] == "trs" or tokens[1] == "del") and isHidden == true and whitelisted[username] then
      if emptyConfirm == username then
        emptyConfirm = ""
        chatbox.sendMessage("Cancelling emptying",{player=username, prefix="GRID"})
      end
      local victim = invbox[whitelisted[username]].getItemInHand()
      if victim ~= nil then
        if tokens[3] == "all" then
          invbox[whitelisted[username]].exportItem("@top", {name=victim.name, nbt=victim.nbt, count=2304})
          chatbox.sendMessage("Attempted to trash all "..victim.displayName, {player=username, prefix="GRID"})
         else
          invbox[whitelisted[username]].exportItem("@top", {name=victim.name, nbt=victim.nbt, count=64})
          chatbox.sendMessage("Attempted to trash "..victim.displayName, {player=username, prefix="GRID"})
        end
      else
        chatbox.sendMessage("I need something to trash!", {player=username, prefix="GRID"})
      end
    end
  end
end

parallel.waitForAll(withdraw, deposit)
