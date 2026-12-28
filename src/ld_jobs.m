function jobs = ld_jobs(kind)
% List of the agents to be trained. One entry for each agent:
%   group  name of the experiment        way    'dqn', 'td3' or 'ppo'
%   take   changes of ld_settings        world  changes of the model
%   name   name of the file with the result in the folder work
jobs = struct('group',{},'way',{},'take',{},'world',{},'name',{});
ways = {'dqn','td3','ppo'};
if strcmp(kind,'store')
    % mean arrival time (days) against the look-ahead time of 4.1 days, contents measured
    for T = [1 2 4 8 16 32 64]
        for w = 1:3
            for seed = 1:5, jobs = add(jobs,'one',ways{w},struct('seed',seed),struct('T',T)); end
        end
    end
    for T = [2 8 32]                                % several stores in series with the same total time
        for w = 1:3
            for seed = 1:3, jobs = add(jobs,'three',ways{w},struct('seed',seed),struct('T',T,'stores',3)); end
        end
    end
    for T = [2 8 32]                                % contents missing among the inputs
        for w = [1 3]
            for seed = 1:3, jobs = add(jobs,'unseen',ways{w},struct('seed',seed),struct('T',T,'seen',false)); end
        end
    end
    for T = [2 8 32]                                % other discount factors
        for seed = 1:3
            jobs = add(jobs,'discount','dqn',struct('seed',seed,'gamma',0.95),struct('T',T));
            jobs = add(jobs,'discount','dqn',struct('seed',seed,'gamma',0.999),struct('T',T));
        end
    end
    for T = [2 8]                                   % few updates of the target network
        for seed = 1:3
            jobs = add(jobs,'updates','dqn',struct('seed',seed,'every',250),struct('T',T));
            jobs = add(jobs,'updates','dqn',struct('seed',seed,'every',1000),struct('T',T));
        end
    end
elseif strcmp(kind,'cracker')
    far = 0.99^(1/24);                              % the look-ahead time of a decision for a day
    for seed = 1:5
        for w = 1:3
            jobs = add(jobs,'usual',ways{w},struct('seed',seed),struct());
            jobs = add(jobs,'charged',ways{w},struct('seed',seed),struct('charged',true));
        end
        % decisions for a day, as many simulated hours and gradient steps (PPO: as many rounds)
        jobs = add(jobs,'daily','dqn',struct('seed',seed,'hold',24,'length',417,'steps',48),struct());
        jobs = add(jobs,'daily','td3',struct('seed',seed,'hold',24,'length',500,'steps',24),struct());
        jobs = add(jobs,'daily','ppo',struct('seed',seed,'hold',24),struct());
        % hourly decisions with the same look-ahead time, trained longer
        jobs = add(jobs,'far','dqn',struct('seed',seed,'gamma',far,'length',30000,'every',20),struct());
        jobs = add(jobs,'far','td3',struct('seed',seed,'gamma',far,'length',120000),struct());
        jobs = add(jobs,'far','ppo',struct('seed',seed,'gamma',far,'rounds',300),struct());
        % a change of the residue fraction from one hour to the next has a cost
        for w = 1:3
            jobs = add(jobs,'linked',ways{w},struct('seed',seed),struct('turn',1));
            jobs = add(jobs,'linked_charged',ways{w},struct('seed',seed),struct('charged',true,'turn',1));
        end
    end
else
    far = 0.99^(1/24);                              % the look-ahead time of a decision for a day
    for seed = 1:5
        for w = 1:3
            jobs = add(jobs,'usual',ways{w},struct('seed',seed),struct());
            jobs = add(jobs,'charged',ways{w},struct('seed',seed),struct('charged',true));
            jobs = add(jobs,'present',ways{w},struct('seed',seed,'gamma',0),struct('charged',true));
        end
        % decisions for a day, as many simulated hours and gradient steps (PPO: as many rounds)
        jobs = add(jobs,'daily','dqn',struct('seed',seed,'hold',24,'length',417,'steps',48),struct());
        jobs = add(jobs,'daily','td3',struct('seed',seed,'hold',24,'length',500,'steps',24),struct());
        jobs = add(jobs,'daily','ppo',struct('seed',seed,'hold',24),struct());
        % hourly decisions with the same look-ahead time, trained longer
        jobs = add(jobs,'far','dqn',struct('seed',seed,'gamma',far,'length',30000,'every',20),struct());
        jobs = add(jobs,'far','td3',struct('seed',seed,'gamma',far,'length',120000),struct());
        jobs = add(jobs,'far','ppo',struct('seed',seed,'gamma',far,'rounds',300),struct());
        % no discount, mean cost per hour, trained longer
        jobs = add(jobs,'mean','dqn',struct('seed',seed,'gamma',1,'mean',true,'length',30000,'every',20),struct());
        jobs = add(jobs,'mean','td3',struct('seed',seed,'gamma',1,'mean',true,'length',120000),struct());
    end
end
end

function jobs = add(jobs,group,way,take,world)
% One more agent; its name is the group and a running number.
n = sum(strcmp({jobs.group},group)) + 1;
jobs(end+1) = struct('group',group,'way',way,'take',take,'world',world,'name',sprintf('%s_%03d',group,n));
end
