<!-- @component a page of prose, like the support and privacy pages -->
<script lang="ts">
    import type { Snippet } from "svelte";
    import { copy } from "./copy.ts";

    interface Props {
        title: string;
        children: Snippet;
    }

    let { title, children }: Props = $props();
</script>

<svelte:head>
    <title>{title} · {copy.pageTitle}</title>
</svelte:head>

<main
    class="mx-auto max-w-2xl px-4 py-12 leading-relaxed sm:py-16 [&_a]:underline [&_a]:underline-offset-4 [&_h2]:mt-10 [&_h2]:font-semibold [&_h2]:text-xl [&_p]:mt-3"
>
    <a class="text-muted-foreground text-sm" href="/">{copy.homeLink}</a>
    <h1 class="mt-6 font-semibold text-3xl tracking-tight">{title}</h1>
    {@render children()}
</main>
