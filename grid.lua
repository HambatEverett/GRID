-- grid 2.0 that is actually good noW

redstone.setOutput("top", false)
local invbox = {peripheral.find("inventory_manager")}
local chatbox = peripheral.find("chat_box")

local whitelisted = {}

for i = 1, #invbox do
  local owner = invbox[i].getOwner()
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
        if inv.getOwner() ~= nil and inv.isSpaceAvailable() then
          inv.addItemToPlayer("down", {count=64})
        end
      end)
    end
  end
end

function deposit()
  while true do
    local event, username, message, uuid, isHidden, messageUtf8 = os.pullEvent("chat")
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
              chatbox.sendMessageToPlayer(table.concat(tokens," ", 3), username, "GRID")
            else
              chatbox.sendMessageToPlayer(":x: I need something to echo!", username, "GRID")
            end
          elseif tokens[2] == "deposit" then
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessageToPlayer("Cancelling emptying",username, "GRID")
            end
            local victim = invbox[whitelisted[username]].getItemInHand()
            if victim ~= nil then
              if tokens[3] == "all" then
                invbox[whitelisted[username]].removeItemFromPlayer("right", {name=victim.name, nbt=victim.nbt, count=2304})
                chatbox.sendMessageToPlayer("Attempted to deposit all "..victim.displayName, username, "GRID")
              else
                invbox[whitelisted[username]].removeItemFromPlayer("right", {name=victim.name, nbt=victim.nbt, count=64})
                chatbox.sendMessageToPlayer("Attempted to deposit "..victim.displayName, username, "GRID")
              end
            else
              chatbox.sendMessageToPlayer(":x: I need something to deposit!", username, "GRID")
            end
          elseif tokens[2] == "trash" then
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessageToPlayer("Cancelling emptying",username, "GRID")
            end
            local victim = invbox[whitelisted[username]].getItemInHand()
            if victim.name ~= nil then
              if tokens[3] == "all" then
                invbox[whitelisted[username]].removeItemFromPlayer("top", {name=victim.name, nbt=victim.nbt, count=2304})
                chatbox.sendMessageToPlayer("Attempted to trash all "..victim.displayName, username, "GRID")
              else
                invbox[whitelisted[username]].removeItemFromPlayer("top", {name=victim.name, nbt=victim.nbt, count=64})
                chatbox.sendMessageToPlayer("Attempted to trash "..victim.displayName, username, "GRID")
              end
            else
              chatbox.sendMessageToPlayer(":x: I need something to trash!", username, "GRID")
            end
          elseif tokens[2] == "empty" and tokens[3] == "confirm" and emptyConfirm == username then
            chatbox.sendMessageToPlayer("Emptying...", username, "GRID")
            redstone.setOutput("back",true)
            sleep(5)
            redstone.setOutput("back",false)
            chatbox.sendMessageToPlayer("...Trash emptied :checkmark:", username, "GRID")
            emptyConfirm = ""
          elseif tokens[2] == "empty" then
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessageToPlayer("Cancelling emptying",username, "GRID")
            else
              chatbox.sendMessageToPlayer("Are you sure? Any items will be permanently lost. Use '$grid empty confirm' to proceed", username, "GRID")
              emptyConfirm = username
            end
          else
            if emptyConfirm == username then
              emptyConfirm = ""
              chatbox.sendMessageToPlayer("Cancelling emptying",username, "GRID")
            end
            chatbox.sendMessageToPlayer(":x: Unknown command. Check your spelling maybe?", username, "GRID")
          end
        else
          if emptyConfirm == username then
            emptyConfirm = ""
            chatbox.sendMessageToPlayer("Cancelling emptying",username, "GRID")
          end
          chatbox.sendMessageToPlayer(":x: Command required for use (e.g. deposit)", username, "GRID")
        end
      else
        chatbox.sendMessageToPlayer(":x: You are not whitelisted!", username, "GRID")
      end
    elseif tokens[1] == "dp" and isHidden == true then
      if emptyConfirm == username then
        emptyConfirm = ""
        chatbox.sendMessageToPlayer("Cancelling emptying",username, "GRID")
      end
      if whitelisted[username] then
        local victim = invbox[whitelisted[username]].getItemInHand()
        if victim ~= nil then
          if tokens[2] == "all" then
            invbox[whitelisted[username]].removeItemFromPlayer("right", {name=victim.name, nbt=victim.nbt, count=2304})
             chatbox.sendMessageToPlayer("Attempted to deposit all "..victim.displayName, username, "GRID")
           else
            invbox[whitelisted[username]].removeItemFromPlayer("right", {name=victim.name, nbt=victim.nbt, count=64})
            chatbox.sendMessageToPlayer("Attempted to deposit "..victim.displayName, username, "GRID")
          end
        else
          chatbox.sendMessageToPlayer(":x: I need something to deposit!", username, "GRID")
        end
      end
    elseif (tokens[1] == "trash" or tokens[1] == "trs" or tokens[1] == "del") and isHidden == true and whitelisted[username] then
      if emptyConfirm == username then
        emptyConfirm = ""
        chatbox.sendMessageToPlayer("Cancelling emptying",username, "GRID")
      end
      local victim = invbox[whitelisted[username]].getItemInHand()
      if victim ~= nil then
        if tokens[3] == "all" then
          invbox[whitelisted[username]].removeItemFromPlayer("top", {name=victim.name, nbt=victim.nbt, count=2304})
          chatbox.sendMessageToPlayer("Attempted to trash all "..victim.displayName, username, "GRID")
         else
          invbox[whitelisted[username]].removeItemFromPlayer("top", {name=victim.name, nbt=victim.nbt, count=64})
          chatbox.sendMessageToPlayer("Attempted to trash "..victim.displayName, username, "GRID")
        end
      else
        chatbox.sendMessageToPlayer(":x: I need something to trash!", username, "GRID")
      end
    end
  end
end

parallel.waitForAll(withdraw, deposit)
