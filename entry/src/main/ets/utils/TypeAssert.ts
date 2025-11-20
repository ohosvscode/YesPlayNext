/**
 * Just a type helper to assert some type to another extended type.
 *
 * @param _value some value to assert.
 * @author Naily Zero <zero@naily.cc>
 * @since 2025
 */
export function typeAssert<T>(_value: unknown): asserts _value is T {}
