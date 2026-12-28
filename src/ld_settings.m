function o = ld_settings(way,kind)
% Settings of the three agents for the simple stores, the cracking unit and the reactor.
% They are explained in ld_dqn, ld_td3 and ld_ppo.
o = struct('gamma',0.99,'stay',104,'rate',1e-3, ...
    'copies',64,'steps',1,'limit',1,'guard',0,'length',10000,'hold',1,'mean',false,'seed',1);
switch way
    case 'dqn', o.every = 50;  o.steps = 2;
    case 'td3', o.follow = 0.05;  o.noise = 0.3;  o.length = 12000;  o.rate = 5e-4;
    case 'ppo', o.lambda = 0.95;  o.rounds = 100;  o.sweeps = 4;  o.noise = 0.5;  o.rate = 3e-4;  o.copies = 128;
end
if strcmp(kind,'cracker'), o.guard = 0.05; end
if strcmp(kind,'reactor'), o.guard = 5; end
end
