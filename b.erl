-module(b).
-compile(export_all).
-compile(nowarn_export_all).

% (Split out of placeholder.erl; see gg.erl.)

start(P, J) ->
    S = spawn(?MODULE, server, [0]),
    [spawn(?MODULE, patriots, [S]) || _ <- lists:seq(1, P)],
    [spawn(?MODULE, jets, [S]) || _ <- lists:seq(1, J)].

% Reference to PID of server
patriots(S) ->
    S ! {self(), patriots}.

% Reference to PID of server
jets(S) ->
    Ref = make_ref(),
    S ! {self(), Ref, jets},
    receive
        {S, Ref, ok} ->
            ok
    end.

server(Patriots) ->
    receive
        {_From, patriots} ->
            server(Patriots + 1);
        {From, Ref, jets} when Patriots > 1 ->
            From ! {self(), Ref, ok},
            server(Patriots - 2)
    end.
