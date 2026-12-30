import { describe, it } from 'node:test'
import { strict as assert } from 'node:assert'
import { truncate } from './output.ts'

describe('truncate', () => {
  it('keeps surrogate pairs whole at the synthetic and CLI budgets', () => {
    assert.equal(truncate('ab😀😀😀cd😀😀ef', 4), 'ab…')

    const workflow = 'x'.repeat(46) + '😀tail'
    assert.equal(truncate(workflow, 48), 'x'.repeat(46) + '…')
  })

  it('preserves complete pairs and the original UTF-16 limit', () => {
    assert.equal(truncate('x'.repeat(45) + '😀tail', 48), 'x'.repeat(45) + '😀…')
    assert.equal(truncate('x'.repeat(49), 48), 'x'.repeat(47) + '…')
    assert.equal(truncate('x'.repeat(48), 48), 'x'.repeat(48))
  })

  it('keeps a one-unit limit and handles a wider column', () => {
    assert.equal(truncate('abc', 1), '…')
    assert.equal(truncate('short', 100), 'short')
    assert.equal(truncate('x'.repeat(98) + '😀tail', 100), 'x'.repeat(98) + '…')
  })
})
