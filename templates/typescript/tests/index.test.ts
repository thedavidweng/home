import { describe, expect, test } from 'bun:test'

import { greet } from '../src/index'

describe('greet', () => {
  test('greets trimmed name', () => {
    expect(greet(' world ')).toBe('Hello, world')
  })

  test('rejects empty name', () => {
    expect(() => greet('   ')).toThrow('name must not be empty')
  })
})
