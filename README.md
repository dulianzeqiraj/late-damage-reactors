# late-damage-reactors

MATLAB code, data and results of the manuscript *Catalyst deactivation in reactors run by learning controllers:
residence times, discounting and a steady-state price* by D. Zeqiraj.

Some decisions in a reactor cause damage that arrives weeks later, for example when a catalyst ages. An agent trained
with deep reinforcement learning counts only a part of this damage, because later costs have a smaller weight in the
training. The code computes

- this part, called the share, for common vessels (`ld_share`) and from a tracer test (`ld_tracer`);
- the price of the slow states from the best steady state (`ld_reactor_steady`, `ld_cracker`). If agents pay it for every
  change of these states, the best steady state satisfies the first-order conditions for every discount factor.
  `ld_reactor_local` checks the conditions under which the reactor returns there after small disturbances;
- agents of three kinds with their own small neural networks (`ld_dqn`, `ld_td3`, `ld_ppo`). They were trained on
  simple stores, on a cracking unit and on a reactor with ageing catalyst, with and without the charge (`ld_work`);
- the steady states at which agents without learning errors keep 500 other reactors (`ld_run_steady`).

## Requirements

MATLAB R2016b or later, no toolbox. The code also runs in GNU Octave. The stored results were computed with its
version 8.4, one thread for each program.

## Share for your own system

    addpath src
    Tg  = -1/24/log(0.99);              % look-ahead time in days: hourly steps, discount factor 0.99
    phi = ld_share('store',45,Tg)       % stirred tank with a mean residence time of 45 days

The other kinds are `'stores'` (several tanks in series), `'delay'` (plug flow), `'dispersion'` (closed vessel with a
Peclet number), `'loop'` (a recycle with a purge) and `'run'` (constant damage for a fixed time). `'most'` gives
the largest share for a mean and a variance.

From a tracer test, with the times `t` and the signals `in` and `out` of a pulse:

    phi = trapz(t,out.*exp(-t/Tg))/trapz(t,out)*trapz(t,in)/trapz(t,in.*exp(-t/Tg))

## Price and training for the reactor

    a = ld_reactor(1,0);                           % hourly decisions, no charge
    s = ld_reactor_steady(a,Inf);                  % best steady state; s.price is the worth of the activity
    b = ld_reactor(1,s.price);                     % the same reactor, every change of the activity is charged
    [agent,info] = ld_dqn(b,ld_settings('dqn','reactor'));
    r = ld_reactor_test({agent},8,1092,1000,0.7);  % three years, eight copies, activity 0.7 at the start

`ld_reactor(1,0,struct('stock',200))` changes a value of the reactor. `ld_reactor_steady(a,Tg)` returns the steady state of
an agent with the look-ahead time `Tg` and no learning errors.

## Running

    ld_run_all

repeats everything. The programs can also be run one by one from this folder. The function `ld_work` is in `src` and needs
`addpath src` before.

| Program | Computes | Article | Minutes |
|---|---|---|---|
| `ld_run_theory` | every formula against an exact computation | 3, 4, 6.1 | 2 |
| `ld_run_tracer` | shares from 243 measured tracer curves | 5.3, 6.2, Table 3 | < 1 |
| `ld_run_steady` | steady states of the reactor, 500 other reactors, wrong prices and wrong models | 5.6, 6.4, 6.5 | 2 |
| `ld_work('store',1,1)`, `ld_run_store` | 180 agents on simple stores | 5.2, 6.1 | 130 |
| `ld_work('cracker',1,1)`, `ld_run_cracker` | 90 agents at the cracking unit, simple rules, controllers with a short plan | 5.4, 6.3, Table 4 | 190 |
| `ld_work('reactor',1,1)`, `ld_run_reactor` | 85 agents at the reactor with ageing catalyst, best rules by dynamic programming | 5.5, 6.4, Table 5 | 200 |
| `ld_run_survey` | look-ahead times of published agents | 5.7, 6.6, Table C.1 | < 1 |
| `ld_run_text` | numbers of the text that follow from the other results, file `text_values.json` | all sections | < 1 |
| `ld_figure1` to `ld_figure10` | figures, in the folder `figures` | Figs. 1 to 10 | 1 |
| `ld_graphical_abstract` | graphical abstract, in the same folder | | < 1 |

The minutes were measured on one processor core. Every trained agent has a file of its own in the folder `work`, and
files that exist are not computed again. The trainings can therefore be shared by several sessions of MATLAB. With
four sessions, session `i` calls `ld_work('reactor',i,4)`.

The results are stored in `results`, and every computed number of the article is taken from these files. `ld_run_text`
and the figures read them, so that they can be run without any training. The random numbers start from fixed seeds, and
the generator is part of the code (`ld_rand`), so that every run returns the same numbers. In GNU Octave, the figures
need the graphics toolkit `qt`.

## Folders

| Folder | Content |
|---|---|
| `.` | programs of the table above |
| `src` | functions; each begins with a description of what it does |
| `data` | tracer tests and settings of published agents |
| `results` | results as JSON files |

## Results

| File in `results` | Content |
|---|---|
| `theory` | largest differences between the formulas and exact computations; lengths of misleading tests |
| `tracer` | mean, spread and shares of every tracer curve; differences from four formulas |
| `steady` | steady state against the look-ahead time, wrong prices, 500 other reactors (`sweep`), wrong models (`model`) |
| `store` | agents on simple stores: share by Theorem 1 (`expected`), share and extra cost of every agent |
| `cracker` | cracking unit: price, shares, rules without training, and for every agent the weekly means |
| `reactor` | reactor: rules, agents (`trained`), weekly means and every agent (`sets`) |
| `survey` | look-ahead times of published agents and what they would mean for the reactor |
| `text_values` | derived numbers of the text |

## Data

**Tracer tests.** Two published data sets are contained in a simplified form. Both are under the licence CC BY-NC 4.0.

- `data/tracer_steps.csv`: 133 step tests in a coiled tube, a plate reactor and a cascade of stirred tanks, from the
  supporting information of Krieger, Fuchs and Collura (2026), https://doi.org/10.1021/acs.oprd.6c00059.
- `data/tracer_pulses.csv`: 39 pulse tests with three repeats in a small fluidized bed, from the supporting information of
  Wang et al. (2025), https://doi.org/10.1021/acs.iecr.5c00001.

The files with the ending `_list` name the vessel and the conditions of each test. In `tracer_steps.csv`, one light beam passes
the inlet and the outlet, so that the signal rises twice. In `tracer_pulses.csv`, the columns `k1` to `k3` hold the
conductivity at the outlet in the three repeats. Seven repeats are not used, because the end
of the pulse is missing (`ld_tracer`).

**Published settings.** `data/published_settings.csv` lists the discount factor and the length of a step in days, as
stated in the studies of Table C.1.

## Licence

MIT for the code (`LICENSE`). The data keep the terms of their sources.
