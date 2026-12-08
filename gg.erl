-module(gg).
-compile(export_all).
-compile(nowarn_export_all).

% (Split out of placeholder.erl, which held two modules in one file:
% Erlang needs one module per file, named after the module.)

start() ->
    spawn(fun() -> server() end).

server() ->
    server_loop().

server_loop() ->
    receive
        {From, Ref, start} ->
            _Pid = spawn(fun() -> servlet(From, Ref) end),
            server_loop();
        Other ->
            io:format("Server received unknown message: ~p~n", [Other]),
            server_loop()
    end.

servlet(ClientPid, Ref) ->
    NumberToGuess = rand:uniform(10),
    servlet_loop(ClientPid, Ref, NumberToGuess).

servlet_loop(ClientPid, Ref, NumberToGuess) ->
    receive
        {ClientPid, Ref, Number} when Number == NumberToGuess ->
            ClientPid ! {gotIt, Ref},
            io:format("Client ~p guessed correctly!~n", [ClientPid]),
            done;
        {ClientPid, Ref, _Number} ->
            ClientPid ! {tryAgain, Ref},
            servlet_loop(ClientPid, Ref, NumberToGuess);
        Other ->
            io:format("Servlet received unknown message: ~p~n", [Other]),
            servlet_loop(ClientPid, Ref, NumberToGuess)
    end.

% Example usage:
% 1. Open an Erlang shell.
% 2. Compile the module by executing `c(gg).`
% 3. Start the server by executing `gg:start().`
% 4. Send a request to play the game: S = gg:start(), Ref = make_ref(), S ! {self(), Ref, start}.
% 5. The server will start handling game requests, and each client will have its servlet process.
