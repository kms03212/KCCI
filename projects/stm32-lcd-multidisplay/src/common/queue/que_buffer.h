#ifndef SRC_COMMON_QUEUE_QUE_BUFFER_H_
#define SRC_COMMON_QUEUE_QUE_BUFFER_H_

#include <stdbool.h>
#include <stdint.h>

typedef struct {
	uint8_t *buf;
	uint8_t elem_size;
	uint8_t capacity;
	volatile uint8_t head;
	volatile uint8_t tail;
} que_buf_t;

void que_buf_init(que_buf_t *que, void *storage, uint16_t elem_size, uint16_t capacity);
bool que_put(que_buf_t *que, void *elem);
bool que_get(que_buf_t *que, void *elem);
bool que_is_empty(que_buf_t *que);
bool que_is_fulll(que_buf_t *que);

#endif /* SRC_COMMON_QUEUE_QUE_BUFFER_H_ */
