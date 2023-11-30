<template>
	<view class="content">
		<uni-card title="应用说明">
			<text class="uni-body">
				这是一个常用工具应用合集<br/>
				有想法或发现 bug 可以联系作者 <em>freewu@github</em>
			</text>
		</uni-card>
		<uni-card>
			<time-line ref="timeLine" location="left" title="更新内容" :data="updateData"  />
		</uni-card>
	</view>
</template>

<script>
	import TimeLine from '../../components/timeline/timeline.vue'
	import { update_logs } from "./data.ts"
	
	export default {
		data() {
			return {
				updateData: update_logs
			}
		},
		components:{
			TimeLine
		},
		onPageScroll() {
			this.$refs.timeLine.getScroll();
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
