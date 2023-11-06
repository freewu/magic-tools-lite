<template>
	<view class="content">
		<uni-card title="应用说明" extra="">
			<text class="uni-body">
				这是一个常用工具应用合集<br/>
				有想法或发现 bug 可以联系作者 <em>freewu@github</em>
			</text>
		</uni-card>
		<uni-card title="更新内容" extra="">
			<time-line ref="timeline" location="left" title="" :data="updateData"  />
		</uni-card>
	</view>
</template>

<script>
	import timeLine from '../../components/timeline/timeline.vue'
	
	export default {
		data() {
			return {
				updateData: [
					{
						date:'2023.11.08',
						title:'新增',
						content:'人民币大写<br/> 世界时钟 <br/>BMI计算器'
					}
				]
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
