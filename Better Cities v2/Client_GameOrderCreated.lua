--TODO:
--citywalls structure?
--add custom Icons for the orders, notably for Found New City & Develop Existing City card plays & City Growth ... etc?

function Client_GameOrderCreated (clientGame, order, skipOrder)
	--check if an AttackTransfer on a player that the local player isn't in a Team or At War with (ie: is in NAP with) occurs, and if so flag it so it's not a surprise that it gets skipped when turn advances
	-- if (order.proxyType == 'GameOrderAttackTransfer') then
	-- 	local toowner = game.LatestStanding.Territories [order.To].OwnerPlayerID;
	-- 	if (toowner ~= game.Us.ID) then return; end --can do anything you want to your own territories

	-- 	--allows attacking of neutral territories, and verification if order is not neutral required for compatibility with other mods
	-- 	--also permits attacking teammates (leave it to the 'Treat Teammates as Enemies' property - this is intentional and strategically useful in games)
	-- 	if (toowner ~= game.Us.ID and toowner ~= WL.PlayerID.Neutral and order.PlayerID ~= WL.PlayerID.Neutral and playersAreTeamMates (toowner, order.PlayerID, game, game.LatestStanding) == false and InWar (order.PlayerID, toowner) == false) then
	-- 		UI.Alert ("You have entered an Attack/Transfer order against a territory whose current owner you are neither in a Team Alliance with nor At War with. The order has not been skipped or blocked at this point, but if the state doesn't change, it will be skipped when the turn advances.\n\nIf you want to attack a player, you must Declare War on them. If you want to transfer units between teammates, you must Propose a Team Alliance");
	-- 	end
	-- end
	if (order.proxyType == "GameOrderDeploy") then
		local terrStructures = clientGame.LatestStanding.Territories [order.DeployOn].Structures;
		--if city is already destroyed (0) or is not present (nil), return or skip according to Mod.Settings
		if (terrStructures == nil or terrStructures [WL.StructureType.City] == 0 or terrStructures [WL.StructureType.City] == nil) then
			--If mod settings say city deploy only, skip. Else return
			if (Mod.Settings.CityDeployOnly) then
				-- clientGame.CreateDialog (function (rootParent, setMaxSize, setScrollable, game, close) dialog = {rootParent=rootParent, setMaxSize=setMaxSize, setScrollable=setScrollable, game=game, close=close}; end);
			    local dialog = createDialog (clientGame);
				dialog.setMaxSize (400, 500);
				local vert = UI.CreateVerticalLayoutGroup (dialog.rootParent).SetFlexibleWidth(1);
				UI.CreateLabel (vert).SetText ("MUST DEPLOY ON TERRITORIES WITH CITIES\n").SetColor ("#FFFF00");
				UI.CreateLabel (vert).SetText ("\nThis game requires deployments to occur on cities. Deployment has been canceled");
	            UI.CreateSnapshot (vert).SetTerritoryIDs ({order.DeployOn}).SetPreferredWidth(100).SetPreferredHeight(100); --add a territory image; TerritoryIDs array: This should be set to an array containing territory IDs. When set, a snapshot of all of the territory IDs supplied will be created and displayed in the snapshot object.
				UI.CreateLabel (vert).SetText (clientGame.Map.Territories [order.DeployOn].Name).SetColor ("#00FFFF");
		        -- UI.CreateImage(middle).SetSprite("imagename.png").SetPreferredWidth(100).SetPreferredHeight(33); --add a graphic; Sprite string: This should the filename of a file in a "UIImages" subfolder in your mod. It can be a png or a jpeg, and cannot be larger than 300 pixels wide or 300 pixels high, and each mod can have up to 15 UIImages.
				UI.CreateHorizontalLayoutGroup (vert); --blank line
				UI.CreateHorizontalLayoutGroup (vert); --blank line
				UI.CreateHorizontalLayoutGroup (vert); --blank line
				buttonForceDeploy = UI.CreateButton (vert).SetText ("Forcibly Deploy to " ..clientGame.Map.Territories [order.DeployOn].Name).SetOnClick (function () addDeployOrder (clientGame, order); dialog.close (); end).SetColor ("#9A2929");
				-- colors.WZyellow = "#ABA500"; colors.WZgreen = "#198225"; colors["WZLight Blue"] = "#50B2E3"; colors.WZblue = "#242D9A"; colors.WZred = "#9A2929";
				UI.CreateLabel (vert).SetText ("\nUse this option to forcibly add this deployment order if you need to deploy in order to commit your turn; the deployed units will be wasted when the turn advances");
				clientGame.HighlightTerritories ({order.DeployOn});
				skipOrder ();
			end
		end
	end
end

function createDialog (clientGame)
	local dialog;
	clientGame.CreateDialog (function (rootParent, setMaxSize, setScrollable, game, close) dialog = {rootParent=rootParent, setMaxSize=setMaxSize, setScrollable=setScrollable, game=game, close=close}; end);
	return (dialog);
end

function addDeployOrder (clientGame, newOrder)
	-- local newOrders = clientGame.Orders;
	-- table.insert (newOrders, newOrder);
	-- clientGame.Orders = newOrders;
	clientGame.Orders = insertOrder (clientGame, newOrder, clientGame.Orders);
	clientGame.HighlightTerritories ({newOrder.DeployOn});
	-- buttonForceDeploy.SetInteractable (false);
	-- clientGame.Orders = forciblyDeploy_OrderList;
end

--find correct spot in order list to add new order based on its phase # so that all orders remain in proper sequence
--if orders are written back the game.Orders out of sequence according to the OccursInPhase property, a runtime error is thrown
function insertOrder (game, newOrder, orderList)
	local intNewOrderPhase = newOrder.OccursInPhase or -1;
	for i, existingOrder in pairs (orderList) do
		local intExistingOrderPhase = existingOrder.OccursInPhase or -1;
		if (intNewOrderPhase < intExistingOrderPhase) then
			table.insert (orderList, i, newOrder);
			if (Game ~= nil and Game.Us ~= nil and Game.Us.ID ~= nil and (Game.Us.ID == 1058239 or Game.Us.ID == 1258355)) then displayOrders (orderList); end
			return orderList;
		end
	end
	table.insert (orderList, newOrder); --if we reach here then new order occurs in phase after all existing orders, so add to end of list
	-- Game.Orders = orderList;
	if (Game ~= nil and Game.Us ~= nil and Game.Us.ID ~= nil and (Game.Us.ID == 1058239 or Game.Us.ID == 1258355)) then displayOrders (orderList); end
	return orderList;
end