module main

import log
import veb
import net.http

struct Context {
	veb.Context
}

struct App {
	veb.Middleware[Context]
}

fn main() {
	mut app := &App{}
	app.use(veb.cors[Context](veb.CorsOptions{
		origins:         ['*']
		allowed_methods: [http.Method.post]
	}))
	veb.run[App, Context](mut app, 8090)
}

@['/data/:filename'; post]
fn (mut app App) data(mut ctx Context, filename string) veb.Result {
	content_type := ctx.get_header(http.CommonHeader.content_type) or { return ctx.no_content() }

	f := http.FileData{
		filename:     filename
		content_type: content_type
		data:         ctx.req.data
	}

	log.info('Received ${filename} with content_type ${content_type} and length ${f.data.len}')
	return ctx.json(f)
}
