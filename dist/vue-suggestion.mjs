import { defineComponent as z, computed as g, ref as k, watch as x, onMounted as A, openBlock as u, createElementBlock as c, normalizeClass as i, createElementVNode as y, withDirectives as P, withKeys as w, withModifiers as b, vModelDynamic as Y, renderSlot as V, Fragment as _, renderList as T, toDisplayString as M, createCommentVNode as O, createBlock as q, resolveDynamicComponent as J } from "vue";
const Q = ["type", "placeholder", "disabled", "maxlength", "id", "onKeydown"], R = ["onClick", "onMouseover"], X = { key: 1 }, B = /* @__PURE__ */ z({
  __name: "VueSuggestion",
  props: {
    modelValue: {},
    itemTemplate: { type: [Object, Function, null] },
    minLen: {},
    setLabel: { type: Function },
    items: {},
    disabled: { type: Boolean },
    loading: { type: Boolean },
    styleClasses: {},
    inputOptions: {},
    suggestionOptions: {}
  },
  emits: ["update:modelValue", "selected", "changed", "clear", "focus", "blur", "key-up", "key-down", "enter"],
  setup(l, { emit: D }) {
    const t = l, m = g(() => ({
      id: "",
      maxlength: 100,
      type: "search",
      placeholder: "",
      styleClasses: "",
      wrapperStyleClasses: "",
      ...t.inputOptions
    })), p = g(() => ({
      listStyleClasses: "",
      groupStyleClasses: "",
      groupHeaderStyleClasses: "",
      itemWrapperStyleClasses: "",
      itemStyleClasses: "",
      ...t.suggestionOptions
    })), $ = g(() => t.minLen ?? 2), f = g(
      () => t.setLabel ?? ((e) => String(e))
    ), a = D, s = k(""), d = k(!1), n = k(0), I = g(() => t.items.reduce((e, r, v) => {
      const h = r.suggestionGroup || "", o = {
        ...r,
        vsItemIndex: v
      }, C = e.find((W) => W.header === h);
      return C ? C.items.push(o) : e.push({
        header: h,
        items: [o]
      }), e;
    }, []));
    function S() {
      return (s.value || "").length >= $.value && t.items.length > 0;
    }
    function F() {
      t.itemTemplate || console.warn(
        "You need to pass `itemTemplate` as the suggestion list item template"
      );
    }
    function j() {
      d.value = S(), n.value = 0, a("changed", s.value);
    }
    function E() {
      a("clear");
    }
    function G() {
      a("focus", s.value), d.value = S();
    }
    function K() {
      a("blur", s.value), setTimeout(() => {
        d.value = !1;
      }, 200);
    }
    function L(e) {
      e && (s.value = f.value(e), a("selected", e)), a("update:modelValue", e);
    }
    function N() {
      a("key-up", s.value), n.value > 0 && (n.value -= 1);
    }
    function H() {
      a("key-down", s.value), n.value < t.items.length - 1 && (n.value += 1);
    }
    function U() {
      d.value && t.items[n.value] && (L(t.items[n.value]), d.value = !1), a("enter", t.items[n.value]);
    }
    return x(
      () => t.modelValue,
      (e) => {
        e && typeof e == "object" && (s.value = f.value(e));
      },
      { deep: !0 }
    ), x(
      () => t.items.length,
      () => {
        d.value = S();
      }
    ), A(() => {
      F(), t.modelValue && typeof t.modelValue == "object" && (s.value = f.value(t.modelValue));
    }), (e, r) => (u(), c("div", {
      class: i([l.styleClasses, "vue-suggestion"])
    }, [
      y("div", {
        class: i([
          { vs__selected: l.modelValue },
          m.value.wrapperStyleClasses,
          "vs__input-group"
        ])
      }, [
        P(y("input", {
          "onUpdate:modelValue": r[0] || (r[0] = (v) => s.value = v),
          type: m.value.type,
          class: i([m.value.styleClasses, "vs__input"]),
          placeholder: m.value.placeholder,
          disabled: l.disabled,
          maxlength: m.value.maxlength,
          id: m.value.id,
          onSearch: E,
          onBlur: K,
          onFocus: G,
          onInput: j,
          onKeydown: [
            w(b(U, ["prevent"]), ["enter"]),
            w(b(N, ["prevent"]), ["up"]),
            w(b(H, ["prevent"]), ["down"])
          ]
        }, null, 42, Q), [
          [Y, s.value]
        ]),
        V(e.$slots, "input-append")
      ], 2),
      l.loading ? V(e.$slots, "loading", {}, () => [
        r[1] || (r[1] = y("div", { class: "vs__loading" }, "Loading...", -1))
      ], void 0, 0) : d.value ? V(e.$slots, "suggestionList", {}, () => [
        y("div", {
          class: i([p.value.listStyleClasses, "vs__list"])
        }, [
          (u(!0), c(_, null, T(I.value, (v, h) => (u(), c("div", {
            class: i(p.value.groupStyleClasses),
            key: h
          }, [
            I.value.length > 1 || v.header ? (u(), c("div", {
              key: 0,
              class: i([
                p.value.groupHeaderStyleClasses,
                "vs__group-header"
              ])
            }, M(v.header), 3)) : O("", !0),
            (u(!0), c(_, null, T(v.items, (o) => (u(), c("div", {
              key: o.vsItemIndex,
              class: i([
                { "vs__item-active": o.vsItemIndex === n.value },
                p.value.itemWrapperStyleClasses,
                "vs__list-item"
              ]),
              onClick: (C) => L(o),
              onMouseover: (C) => n.value = o.vsItemIndex
            }, [
              y("div", {
                class: i(p.value.itemStyleClasses)
              }, [
                l.itemTemplate ? (u(), q(J(l.itemTemplate), {
                  key: 0,
                  item: o
                }, null, 8, ["item"])) : (u(), c("span", X, M(f.value(o)), 1))
              ], 2)
            ], 42, R))), 128))
          ], 2))), 128))
        ], 2)
      ], void 0, 1) : O("", !0)
    ], 2));
  }
}), ee = {
  install(l) {
    l.component("VueSuggestion", B), l.component("vue-suggestion", B);
  }
};
export {
  B as VueSuggestion,
  ee as default
};
