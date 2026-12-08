-module(bar).
-compile(export_all).
-compile(nowarn_export_all).

start(P, J) ->
    S = spawn(?MODULE, server, [0]), % server/1 takes one argument
    [spawn(?MODULE, patriots, [S]) || _ <- lists:seq(1, P)],
    [spawn(?MODULE, jets, [S]) || _ <- lists:seq(1, J)].

%Reference to PID of server
patriots(S) ->
    S ! {patriots}. % a tuple, to match what the server receives

%Reference to PID of server
jets(S) ->
    S ! {self(), jets},
    receive
        {ok} ->
            ok
    end.

%Counters for partiots available for justifying
server(Delta) ->
    receive
        {patriots} -> % was misspelled "partiots", so no patriot was ever counted
            server(Delta + 1);
        {From, jets} when Delta > 1 ->
            From ! {ok},
            server(Delta - 2)
    end.
