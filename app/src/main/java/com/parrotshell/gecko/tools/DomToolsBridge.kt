package com.parrotshell.gecko.tools

object DomToolsBridge {
    fun buildInjectJs(html: String): String {
        val escaped = html.replace("\\", "\\\\").replace("`", "\\`").replace("$", "\\$")
        return """
            (() => {
              const target = document.querySelector('[data-ps-target]') || document.body;
              if (target) target.insertAdjacentHTML('beforeend', `$escaped`);
            })();
        """.trimIndent()
    }

    val inspectPickJs: String = """
        (() => {
          const onClick = (e) => {
            e.preventDefault(); e.stopPropagation();
            const el = e.target;
            el.setAttribute('data-ps-target', '1');
            alert(el.tagName + '#' + el.id + '.' + el.className);
            document.removeEventListener('click', onClick, true);
          };
          document.addEventListener('click', onClick, true);
        })();
    """.trimIndent()
}
