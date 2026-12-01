<!-- @component the head shared by every page -->
<script lang="ts">
    import "asciimath-unicode/src/theme.css";
    import icon from "asciimath-unicode/static/am.svg";
    import type { Snippet } from "svelte";
    import { copy } from "../copy.ts";

    let { children }: { children: Snippet } = $props();

    const jsonLd = {
        "@context": "https://schema.org",
        "@type": "SoftwareApplication",
        name: copy.pageTitle,
        url: "https://ascii.hafa.cc/",
        description: copy.pageDescription,
        applicationCategory: "UtilitiesApplication",
        operatingSystem: "Chrome, macOS, Windows",
        isAccessibleForFree: true,
        offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
        sameAs: ["https://github.com/hafacc/asciimath-unicode"],
        license:
            "https://github.com/hafacc/asciimath-unicode/blob/main/LICENSE",
    };
    // the closing tag is split so it can't end this block
    const jsonLdTag = `<script type="application/ld+json">${JSON.stringify(jsonLd)}</${"script"}>`;
</script>

<svelte:head>
    <link rel="icon" href={icon}>
    <!-- biome-ignore lint/nursery/noSvelteAtHtmlTags: built from the constants above, not from input -->
    {@html jsonLdTag}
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
