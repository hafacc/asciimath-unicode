<!-- @component the head shared by every page -->
<script lang="ts">
    import "asciimath-unicode/src/theme.css";
    import icon from "asciimath-unicode/static/am.svg";
    import type { Snippet } from "svelte";
    import { copy } from "../copy.ts";

    let { children }: { children: Snippet } = $props();
</script>

<svelte:head>
    <title>{copy.pageTitle}</title>
    <meta name="description" content={copy.pageDescription}>
    <link rel="icon" href={icon}>
</svelte:head>

{@render children()}

<footer
    class="mx-auto flex max-w-240 flex-wrap justify-center gap-x-6 gap-y-2 px-4 pb-10 text-muted-foreground text-sm"
>
    {#each copy.footerLinks as link (link.url)}
        <a
            class="underline-offset-4 hover:text-foreground hover:underline"
            href={link.url}
            >{link.label}</a
        >
    {/each}
</footer>
