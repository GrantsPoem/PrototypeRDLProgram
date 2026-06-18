%%%%%%%%%%%%%%%%%%%%%%%%%%%
% DICTIONARY ESTABLISHMENT
%%%%%%%%%%%%%%%%%%%%%%%%%%%

dict = containers.Map();

%%%%%%%%%%%%%%%%%%%%%%%%%%%
% FUNCTIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%
% FIND SHEET
%%%%
function sheetName = findSheet(filename, target)
    [~, sheets] = xlsfinfo(filename);
    match = contains(sheets, target, "IgnoreCase", true);

    if ~any(match)
        error("Unable to find Sheet: '%s' was found in workbook '%s'.", target, filename);
    end

    sheetName = sheets{find(match,1)};
end


%%%%
% ALTITUDE LIST
%%%%
function dict = AltitudeData(dict, filename)

    sheetname = findSheet(filename, "Altitude");
    keysList = keys(dict);

    for r = 1:numel(keysList)
        rowData = readmatrix(filename, "Sheet", sheetname, "Range", sprintf("A%d:Z%d", r+1, r+1));
        rowData = rowData(~isnan(rowData));

        altvalues = dict(keysList{r});
        altvalues{2} = rowData;

        dict(keysList{r}) = altvalues;
    end
end


%%%%
% ROCKET INFORMATION (FIRST LIST)
%%%%
function dict = RocketInfo(dict, filename)
    rocketSheet = findSheet(filename, "Rocket");
    data = readcell(filename, "Sheet", rocketSheet);

    for r = 2:size(data,1)
        rocketName = string(data{r,1});
        infoList = data(r, 2:7);

        if all(cellfun(@isnumeric, infoList))
            infoList = cell2mat(infoList);
        end

        dict(rocketName) = { infoList, [] };
    end

    dict = AltitudeData(dict, filename);
end



%%%%
% PLOTTING THE ALTITUDE
%%%%
function rcktaltsplot(dict)

    keysList = keys(dict);

    fprintf("Available rockets:\n");
    for i = 1:numel(keysList)
        fprintf("  %s\n", keysList{i});
    end

    while true
        rocketName = input("For which rocket would you like to see the altitudes graphed?: ", "s");

        if ~isKey(dict, rocketName)
            fprintf("Rocket '%s' not found. Please enter one of the displayed names.\n", rocketName);
        else
            break
        end
    end

    alts = dict(rocketName);
    y   = alts{2};
    x = 0.5 * (0:length(y)-1);

    figure;
    plot(x, y, 'LineWidth', 2);
    xlabel('Time (0.5 seconds)');
    ylabel('Altitude');
    title(sprintf('Altitude Graph for %s', rocketName));
    grid on;

end



%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MAIN PROGRAM
%%%%%%%%%%%%%%%%%%%%%%%%%%%

dict = RocketInfo(dict, "Rocket_Information.xlsx");
dict = AltitudeData(dict, "Rocket_Information.xlsx");


while true
    rocketyn = input("Would you like to see information on a rocket? (1 = yes, 0 = no): ");

    if rocketyn == 0
        break
    end

    keysList = keys(dict);
    fprintf("\nAvailable rockets:\n");
    for i = 1:numel(keysList)
        fprintf("  %s\n", keysList{i});
    end

    rocketName = input("Name a rocket you'd like to see?: ", "s");

    if ~isKey(dict, rocketName)
        fprintf("Rocket '%s' not found. Try again.", rocketName);
        continue
    end

    val = dict(rocketName);
    info = val{1};


    fprintf("\n-- %s --\n", rocketName);
    fprintf("Status: %s\n", string(info{1}));
    fprintf("Maximum Altitude Achieved: %s\n", string(info{2}));
    fprintf("Maximum Velocity Achieved: %s\n", string(info{3}));
    fprintf("Maximum Acceleration Achieved: %s\n", string(info{4}));
    fprintf("Condition: %s\n", string(info{5}));
    fprintf("Notes: %s\n\n", string(info{6}));

    next = input("Enter 1 to see the rocket's altitude graph, or 0 to see another rocket's information: ");

    if next == 1
        rcktaltsplot(dict);
        break
    end

    fprintf("\n");
end
