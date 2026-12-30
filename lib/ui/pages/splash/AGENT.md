# Abertura do aplicativo

- `SplashPage` recebe o `SplashViewModel` injetado e o descarta em seu ciclo de vida.
- `SplashViewModel` consulta a partida ativa por `Command0` e decide a rota de destino sem `BuildContext`.
- A página aguarda a conclusão da animação e do comando antes de navegar por `go_router`.
- Erros de carregamento oferecem nova tentativa sem sortear nem descartar a partida.
