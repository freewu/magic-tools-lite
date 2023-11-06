<template>
	<view class="content">
		<uni-card title="应用说明">
			<text class="uni-body">
				这是一个常用工具应用合集<br/>
				有想法或发现 bug 可以联系作者 <em>freewu@github</em>
			</text>
		</uni-card>
		<uni-card>
			<time-line ref="timeline" location="left" title="更新内容" :data="updateData"  />
		</uni-card>
	</view>
</template>

<script>
	import timeLine from '../../components/timeline/timeline.vue'
	import * as d from "./data.js"
	
	export default {
		data() {
			return {
				updateData: d.default.updateData
			}
		},
		components:{
			timeLine
		},
		onPageScroll() {
			this.$refs.timeline.getScroll();
		},
		methods: {

		}
	}
</script>

<style>
.uni-body em {
	margin-left: 5rpx;
	color: darkred;
}
</style>
