% ardupilog is required
%log = Ardupilog('log_21_2025-9-4-14-23-34.bin'); %лодка
%log = Ardupilog('log_29_2025-9-5-16-21-38.bin'); %лодка
%log = Ardupilog('00000103.BIN'); %дрон
%log = Ardupilog('00000003.BIN'); %дрон
%log = Ardupilog('00000008.BIN'); % 08 и 16 - гироось
log = Ardupilog('00000016.BIN');
log_struct = log.getStruct();
mapper = flightLogSignalMapping;
% In Flight Log Analyzer - Import - From Workspace - mapper \w log_struct

% ACC, GYR - empty

%% GPS
% filter GPS
gps_filter = find(log_struct.GPS.NSats >= 4);
% main
timeAccessGPS = @(x)seconds(x.GPS.TimeS(gps_filter));
gpsAccess = @(x)[x.GPS.Lat(gps_filter) x.GPS.Lng(gps_filter) x.GPS.Alt(gps_filter)...
    x.GPS.Spd(gps_filter) x.GPS.GCrs(gps_filter) x.GPS.NSats(gps_filter)];
mapSignal(mapper, "GPS", timeAccessGPS, gpsAccess,...
    ["Latitude" "Longitude" "Altitude" "GroundSpeed"...
    "CourseAngle" "SatellitesVisible"],...
    ["degree" "degree" "m" "m/s" "degree" "N/A"]);

%% ATT
timeAccessATT = @(x)seconds(x.ATT.TimeS);
attAccessEuler = @(x)[x.ATT.Roll x.ATT.Pitch x.ATT.Yaw];
mapSignal(mapper, "AttitudeEuler", timeAccessATT, attAccessEuler);

%% IMU
timeAccessIMU = @(x)seconds(x.IMU.TimeS);
attAccessGyro = @(x)[x.IMU.GyrX x.IMU.GyrY x.IMU.GyrZ];
mapSignal(mapper, "Gyro", timeAccessIMU, attAccessGyro);
attAccessRate = @(x)[x.IMU.AccX x.IMU.AccY x.IMU.AccZ];
mapSignal(mapper, "AttitudeRate", timeAccessIMU, attAccessRate);

%% not used
nedAccess = @(x)lla2ned([x.GPS.Lat(2700:end) x.GPS.Lng(2700:end) x.GPS.Alt(2700:end)]);
mapSignal(mapper, "LocalNED", timeAccessGPS, nedAccess);
mapSignal(mapper, "LocalNEDTarget", timeAccessGPS, nedAccess);

%% "MAG" ??? - not working
timeAccessXKF = @(x)seconds(x.XKF2.TimeS);
magAccess = @(x)[x.XKF2.MX x.XKF2.MY x.XKF2.MZ];
mapSignal(mapper, "Mag", timeAccessXKF, magAccess);

%% BARO
timeAccessBARO = @(x)seconds(x.BARO.TimeS);
baroAccess = @(x)[x.BARO.Press x.BARO.Alt x.BARO.Temp];
mapSignal(mapper, "Barometer", timeAccessBARO, baroAccess);

%% MODES
% Mode codes for rover (0-17); access - MODES_ROVER(mode+1);
MODES_ROVER = {'MANUAL' 'ACRO' 'TEST' 'STEERING' 'HOLD' 'LOITER'...
    'FOLLOW' 'SIMPLE' 'DOCK' 'CIRCLE' 'AUTO' 'RTL' 'SMART_RTL'...
    '-' '-' 'GUIDED' 'INITIALIZING' 'MAN_ANGLE'}; % platform=='ArduRover'
% Mode codes for copter (0-28); access - MODES_COPTER(mode+1);
MODES_COPTER = {'ACRO' 'ALT_HOLD' 'AUTO' 'GUIDED' 'LOITER' 'TRL'...
    'CIRCLE' '-' 'LAND' '-' 'DRIFT' '-' 'SPORT' 'FLIP' 'AUTOTUNE'...
    'POSHOLD' 'BRAKE' 'THROW' 'AVOID_ADSB' 'GUIDED_NOGPS' 'SMART_RTL'...
    'FLOWHOLD' 'FOLLOW' 'ZIGZAG' 'SYSTEMID' 'AUTOROTATE' 'AUTO_RTL'...
    'TURTLE'}; % platform=='ArduCopter'
%check length
if (numel(log_struct.MODE.Mode) == 0)
    warning('Flight mode signal is empty; skipping.\n');
else
    timeAccessMODE = @(x)seconds(x.MODE.TimeS);
    %if log_struct.platform == 'ArduRover'
        %modeAccess = @(x)[MODES_ROVER{x.MODE.Mode + 1}];
    %elseif log_struct.platform == 'ArduCopter'
    %    modeAccess = @(x)[MODES_COPTER{x.MODE.Mode + 1}];
    %else
        modeAccess = @(x)[x.MODE.Mode];
    %end
    mapSignal(mapper, "FlightMode", timeAccessMODE, modeAccess, "Mode");
end



%info(mapper, "Signal") % report predefined signal readiness

%info(mapper,"Plot") % report predefined plot readiness

%show(mapper, log_struct); % show all available predefined plots