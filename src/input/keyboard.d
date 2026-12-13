module dulse_sdl.input.keyboard;

import dulse_core.core.container.ring_buffer;
import dulse_core.input.device.keyboard;
import dulse_core.input.event.event;
import dulse_core.input.state.keyboard;
import sdl.keyboard;

void catch_up(ref KeyboardState state) nothrow @safe
{
	foreach (key, pressed; get_keyboard_state())
	{
		state[cast(Scancode) key].pressed = pressed;
	}
	return;
}

const(bool)[] get_keyboard_state() nothrow @trusted
{
	scope int* count_key;
	scope const(bool)* key_list_ptr;
	key_list_ptr = SDL_GetKeyboardState(count_key);
	return key_list_ptr[0 .. cast(size_t) count_key].idup;
}
