## Floorp flake
A Nix flake to make floorp work again.
This flake is entirely intended for my personal use. I am supporting this entirely for usage in my personal capacity. That being said, I'm not what I would consider a good developer or anything, I basically grabbed what *was* in nixpkgs, then yapped at Claude to help me get it to a point I *hopefully* hardly need to interact with it.

If you choose to use this, do so at your own risk. It may break, it may not work right, or it may not even be packaged correctly at times. 
You *may* have more luck with [FyukMdda](https://github.com/FyukMdaa/Floorp-flake)'s flake, that said I haven't looked at it so I am not vouching for it in terms of safety or usability.

If PRs or issues come in, I may look at them, I may not. 

All that said, I understand why nixpkgs dropped floorp based on the nixpkgs PR `#594421`, but I think there could've been a better way of doing so.

If you didn't know how to package it yourself or create a flake like this one, didn't want to use FyukMdda's flake, and didn't want to yap at an LLM for help, then now you'd at best be stuck using the last updated version on nixpkgs 25.11 which was `12.14.X` at best since it was dropped from `26.05`, `26.11` and `unstable` at the same time, when the latest packaged version before the drop was `12.21.1`. 

In an ideal world I think it would've been best to leave it alone with the `26.05`release. since it is already being deprecated, that way people would've still had time to find it in [search.nixos.org](search.nixos.org) (as of 12/11/26, you can still see a `26.05 (deprecated)` search tab) and would've been able to quickly create a nixpkgs overlay that still packaged the latest version that had been packaged before the drop.

Regardless of my criticism, thanks nixpkgs for packaging floorp while you did.
