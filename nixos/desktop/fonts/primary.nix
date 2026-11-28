{ sansSerif, monospace, ... }:

{
  sans = builtins.head (sansSerif ++ [ "sans-serif" ]);
  mono = builtins.head (monospace ++ [ "monospace" ]);
}
