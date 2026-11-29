local component = require("component")
local os = require("os")
local sides = require("sides")

if not component.isAvailable("transposer") then print("Missing Transposer") os.exit() end
if not component.isAvailable("fluid_interface") then print("Missing ME Interface") os.exit() end

local transposer = component.transposer
local me = component.fluid_interface

-- ===================== CONFIG =====================
local sideInput      = sides.down
local sideInterface   = sides.south
local sideQuadInput   = sides.north

local sleep = 6
-- ==================================================

local map = {
    ["Infinity Dust"]           = { id = "plasma.infinity", label = "Infinity Plasma" },
    ["Hypogen Dust"]            = { id = "plasma.hypogen", label = "Hypogen Plasma" },
    ["Chromatic Glass Dust"]    = { id = "plasma.chromaticglass", label = "Chromatic Glass Plasma" },
    ["Rhugnor Dust"]            = { id = "plasma.rhugnor", label = "Rhugnor Plasma" },
    ["Dragonblood Dust"]        = { id = "plasma.dragonblood", label = "Dragonblood Plasma" },
    ["Draconium Dust"]          = { id = "plasma.draconium", label = "Draconium Plasma" },
    ["Awakened Draconium Dust"] = { id = "plasma.draconiumawakened", label = "Awakened Draconium Plasma" },
    ["Bedrockium Dust"]         = { id = "plasma.bedrockium", label = "Bedrockium Plasma" },
    ["Celestial Tungsten Dust"] = { id = "plasma.celestialtungsten", label = "Celestial Tungsten Plasma" },
    ["Cosmic Neutronium Dust"]  = { id = "plasma.cosmicneutronium", label = "Cosmic Neutronium Plasma" },
    ["Tritanium Dust"]          = { id = "plasma.tritanium", label = "Tritanium Plasma" },
    ["Neutronium Dust"]         = { id = "plasma.neutronium", label = "Neutronium Plasma" },
    ["Ichorium Dust"]           = { id = "plasma.ichorium", label = "Ichorium Plasma" },
    ["Flerovium Dust"]          = { id = "plasma.flerovium_gt5u", label = "Flerovium Plasma" }
}

local multiplier = 144

while true do
    local inventory = transposer.getAllStacks(sideInput)
    local foundItemName = nil
    local foundItemSlot = nil

    if inventory then
        for slot, item in ipairs(inventory) do
            if next(item) then 
                foundItemName = item.label or item.name
                foundItemSlot = slot
                break 
            end
        end
    end

    if not foundItemName then
        print("Input is empty. Waiting...")
    else
        print("Found " .. foundItemName)

        if not map[foundItemName] then
            print("Invalid item")
        else
            local targetFluid = map[foundItemName]
            print("Returning " .. targetFluid.label)
            
            me.setFluidInterfaceConfiguration(0, {name = targetFluid.id, amount = 0})
  
            local tankFluids = transposer.getFluidInTank(sideQuadInput)

            local amountA       = tankFluids[1].amount
            local amountB       = tankFluids[2].amount
            local returnTank    = tankFluids[3].amount
            
            local difference = math.abs(amountA - amountB)
            local calculatedAmount = difference * multiplier

            print(string.format("Difference: %d L", difference))
            print(string.format("Returning: %d L", calculatedAmount))
            
            if returnTank > 0 then
                print("Return tank is not empty. Waiting...")
            else
                local interfaceAmount = transposer.getFluidInTank(sideInterface)[1].amount
                
                if interfaceAmount < calculatedAmount then
                    print(string.format("Interface has %d L / Need %d L", interfaceAmount, calculatedAmount))
                else
                    print("Transferring " .. calculatedAmount .. " L")
                    transposer.transferFluid(sideInterface, sideQuadInput, calculatedAmount)

                    print("Returning item")
                    transposer.transferItem(sideInput, sideInterface, 1, foundItemSlot)
                    
                    print("Done")
                end
            end
        end
    end
    
    print("\n")
    os.sleep(sleep)
end