import { Component } from 'vue';
import { InputOptions, SuggestionItem, SuggestionOptions } from '../types';

declare function __VLS_template(): {
    "input-append"?(_: {}): any;
    loading?(_: {}): any;
    suggestionList?(_: {}): any;
};
declare const __VLS_component: import('vue').DefineComponent<import('vue').ExtractPropTypes<__VLS_TypePropsToRuntimeProps<{
    modelValue?: SuggestionItem | string | number | null;
    itemTemplate?: Component | null;
    minLen?: number;
    setLabel?: (item: SuggestionItem) => string;
    items?: SuggestionItem[];
    disabled?: boolean;
    loading?: boolean;
    styleClasses?: string | string[] | Record<string, boolean>;
    inputOptions?: InputOptions;
    suggestionOptions?: SuggestionOptions;
}>>, {}, {}, {}, {}, import('vue').ComponentOptionsMixin, import('vue').ComponentOptionsMixin, {
    "update:modelValue": (value: SuggestionItem | null) => void;
    selected: (item: SuggestionItem) => void;
    changed: (searchText: string) => void;
    clear: () => void;
    focus: (searchText: string) => void;
    blur: (searchText: string) => void;
    "key-up": (searchText: string) => void;
    "key-down": (searchText: string) => void;
    enter: (item: SuggestionItem | undefined) => void;
}, string, import('vue').PublicProps, Readonly<import('vue').ExtractPropTypes<__VLS_TypePropsToRuntimeProps<{
    modelValue?: SuggestionItem | string | number | null;
    itemTemplate?: Component | null;
    minLen?: number;
    setLabel?: (item: SuggestionItem) => string;
    items?: SuggestionItem[];
    disabled?: boolean;
    loading?: boolean;
    styleClasses?: string | string[] | Record<string, boolean>;
    inputOptions?: InputOptions;
    suggestionOptions?: SuggestionOptions;
}>>> & Readonly<{
    onClear?: (() => any) | undefined;
    "onUpdate:modelValue"?: ((value: SuggestionItem | null) => any) | undefined;
    onSelected?: ((item: SuggestionItem) => any) | undefined;
    onChanged?: ((searchText: string) => any) | undefined;
    onFocus?: ((searchText: string) => any) | undefined;
    onBlur?: ((searchText: string) => any) | undefined;
    "onKey-up"?: ((searchText: string) => any) | undefined;
    "onKey-down"?: ((searchText: string) => any) | undefined;
    onEnter?: ((item: SuggestionItem | undefined) => any) | undefined;
}>, {}, {}, {}, {}, string, import('vue').ComponentProvideOptions, true, {}, any>;
declare const _default: __VLS_WithTemplateSlots<typeof __VLS_component, ReturnType<typeof __VLS_template>>;
export default _default;
type __VLS_NonUndefinedable<T> = T extends undefined ? never : T;
type __VLS_TypePropsToRuntimeProps<T> = {
    [K in keyof T]-?: {} extends Pick<T, K> ? {
        type: import('vue').PropType<__VLS_NonUndefinedable<T[K]>>;
    } : {
        type: import('vue').PropType<T[K]>;
        required: true;
    };
};
type __VLS_WithTemplateSlots<T, S> = T & {
    new (): {
        $slots: S;
    };
};
