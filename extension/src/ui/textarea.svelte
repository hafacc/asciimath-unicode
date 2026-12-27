<!-- @component a multi-line text box -->
<script lang="ts">
    import type { HTMLTextareaAttributes } from "svelte/elements";
    import { cn } from "./utils.ts";

    interface Props extends HTMLTextareaAttributes {}

    let { class: className, ...rest }: Props = $props();
</script>

<textarea
    data-slot="textarea"
    class={cn(
        "border-border bg-card text-card-foreground placeholder:text-muted-foreground focus-visible:border-ring focus-visible:ring-ring/30 w-full resize-none rounded-2xl border px-6 py-5 transition-colors outline-none focus-visible:ring-[3px]",
        className,
    )}
    {...rest}
></textarea>
