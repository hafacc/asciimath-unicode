<!-- @component a keyboard key -->
<script lang="ts">
    import type { HTMLAttributes } from "svelte/elements";
    import { cn } from "./utils.ts";

    interface Props extends HTMLAttributes<HTMLElement> {}

    let { class: className, children, ...rest }: Props = $props();
</script>

<kbd
    data-slot="kbd"
    class={cn(
        "border-input bg-background inline-flex h-7 min-w-7 items-center justify-center rounded-md border border-b-2 px-2 font-mono text-[13px]",
        className,
    )}
    {...rest}
>
    {@render children?.()}
</kbd>
