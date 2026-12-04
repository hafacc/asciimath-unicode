<!-- @component a page's title, description and the tags search engines and link previews read -->
<script lang="ts">
    import { copy } from "./copy.ts";

    interface Props {
        /** where the page sits under the site root, empty for the root */
        path: string;
        title: string;
        description: string;
    }

    let { path, title, description }: Props = $props();

    const siteUrl = "https://ascii.hafa.cc";
    const imageUrl = `${siteUrl}/og.png`;
    const url = $derived(`${siteUrl}/${path}`);
</script>

<svelte:head>
    <title>{title}</title>
    <meta name="description" content={description}>
    <link rel="canonical" href={url}>
    <meta property="og:type" content="website">
    <meta property="og:url" content={url}>
    <meta property="og:site_name" content={copy.pageTitle}>
    <meta property="og:locale" content="en_US">
    <meta property="og:title" content={title}>
    <meta property="og:description" content={description}>
    <meta property="og:image" content={imageUrl}>
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">
    <meta property="og:image:alt" content={copy.pageTitle}>
    <meta name="twitter:card" content="summary_large_image">
</svelte:head>
