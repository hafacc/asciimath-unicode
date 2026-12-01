<!-- @component how to get help -->
<script lang="ts">
    import { copy } from "../../copy.ts";
    import TextPage from "../../text-page.svelte";
</script>

<TextPage
    title="Support"
    path="support"
    description="How to get help with the Ascii Math Unicode Chrome extension and keyboards, report a bug, or get math converting when nothing happens."
>
    <p>
        Questions or problems with the Chrome extension or the keyboard? Email
        <a href="mailto:{copy.supportEmail}">{copy.supportEmail}</a>.
    </p>
    <p>
        Found a bug or have an idea?
        <a href="https://github.com/hafacc/asciimath-unicode/issues/new"
            >Open an issue on GitHub</a
        >. Ascii Math Unicode is open source; its code is
        <a href="https://github.com/hafacc/asciimath-unicode">on GitHub</a>.
    </p>

    <h2>If nothing converts</h2>
    <p>
        In Chrome, click the extension's icon to turn it on for the page before
        you type. Chrome doesn't let extensions run on some pages, like the
        Chrome Web Store and Chrome's own settings.
    </p>
    <p>
        On a Mac, pick Ascii Math Unicode from the input menu in the menu bar.
        macOS turns keyboards like it off in password fields.
    </p>
    <p>
        On Windows, pick Ascii Math Unicode from the input indicator in the
        taskbar, or press Windows key+Space until it's chosen. It stays off in
        password fields.
    </p>
    <p>
        Everywhere, type the math between your markers, $$ unless you changed
        them in the options, like $$x^2$$.
    </p>

    <h2>Warranty</h2>
    <p>
        Ascii Math Unicode is provided as is, without warranty of any kind. Use
        it at your own risk.
    </p>
</TextPage>
