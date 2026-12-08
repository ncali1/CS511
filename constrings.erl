-module(constrings).
-compile(nowarn_unused_vars).
-compile([export_all]).

start() ->
    spawn(?MODULE, server, [[]]).

client(ServerPid) ->
    ServerPid ! {start, self()},
    % Each piece says which client it belongs to
    ServerPid ! {add, self(), "h"},
    ServerPid ! {add, self(), "e"},
    ServerPid ! {add, self(), "l"},
    ServerPid ! {add, self(), "l"},
    ServerPid ! {add, self(), "o"},
    ServerPid ! {done, self()},
    receive
        {ServerPid, Str} ->
            io:format("Done: ~p~s~n", [self(), Str])
    end.

server(ActiveClients) ->
    receive
        {start, ClientPid} ->
            NewActiveClients = [{ClientPid, []} | ActiveClients],
            server(NewActiveClients);
        {add, ClientPid, String} ->
            % (this used self(), the server's own pid, which matches no client)
            NewActiveClients = add_string(ActiveClients, ClientPid, String),
            server(NewActiveClients);
        {done, ClientPid} ->
            {Result, NewActiveClients} = concat_strings(ActiveClients, ClientPid, []),
            ClientPid ! {self(), Result},
            server(NewActiveClients)
    end.

add_string(ActiveClients, ClientPid, String) ->
    lists:map(
        fun
            ({Pid, Acc}) when Pid == ClientPid -> {Pid, [String | Acc]};
            (Other) -> Other
        end,
        ActiveClients
    ).

concat_strings(ActiveClients, ClientPid, Init) ->
    % Result must be a fresh variable: it used to be the (already bound)
    % third argument, so the match below failed for any non-empty string
    {Result, NewActiveClients} = lists:foldl(
        fun
            ({Pid, Acc}, {_ResultAcc, NewClients}) when Pid == ClientPid ->
                {list_to_binary(lists:reverse(Acc)), NewClients};
            (Other, {ResultAcc, NewClients}) ->
                {ResultAcc, [Other | NewClients]}
        end,
        {Init, []},
        ActiveClients
    ),
    {Result, NewActiveClients}.
